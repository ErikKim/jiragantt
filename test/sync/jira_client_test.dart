import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jiragantt/data/jira_client.dart';

/// Minimal scriptable HttpClientAdapter — each request consults a queue of
/// canned responses keyed by path.
class _FakeAdapter implements HttpClientAdapter {
  final Map<String, List<ResponseBody Function(RequestOptions)>> handlers;
  final List<RequestOptions> calls = [];
  _FakeAdapter(this.handlers);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream,
      Future<dynamic>? cancelFuture) async {
    calls.add(options);
    final list = handlers[options.path];
    if (list == null || list.isEmpty) {
      throw StateError('no handler for ${options.path}');
    }
    final h = list.removeAt(0);
    return h(options);
  }
}

ResponseBody _json(int status, Object body, {Map<String, List<String>>? headers}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      'content-type': ['application/json'],
      if (headers != null) ...headers,
    },
  );
}

void main() {
  group('JiraClient', () {
    test('paging: 300 issues / maxResults=100 → 3 calls', () async {
      List<Map<String, dynamic>> page(int start, int n) => [
            for (var i = 0; i < n; i++)
              {
                'key': 'PROJ-${start + i + 1}',
                'fields': {
                  'summary': 'issue ${start + i + 1}',
                  'status': {
                    'name': 'To Do',
                    'statusCategory': {'key': 'new'}
                  },
                  'issuetype': {'name': 'Task'},
                  'updated': '2026-04-17T00:00:00.000+0000',
                }
              }
          ];

      final adapter = _FakeAdapter({
        '/rest/api/2/search': [
          (req) => _json(200, {
                'issues': page(0, 100),
                'startAt': 0,
                'maxResults': 100,
                'total': 300,
              }),
          (req) => _json(200, {
                'issues': page(100, 100),
                'startAt': 100,
                'maxResults': 100,
                'total': 300,
              }),
          (req) => _json(200, {
                'issues': page(200, 100),
                'startAt': 200,
                'maxResults': 100,
                'total': 300,
              }),
        ],
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final c = JiraClient(
        baseUrl: 'https://jira.example.com',
        token: 'tok',
        dio: dio,
      );

      final all = <Map<String, dynamic>>[];
      var startAt = 0;
      while (true) {
        final p = await c.search(jql: 'project=PROJ', startAt: startAt);
        all.addAll(p.issues);
        if (!p.hasMore) break;
        startAt += p.issues.length;
      }
      expect(all.length, 300);
      expect(adapter.calls.length, 3);
    });

    test('401 → AuthExpired', () async {
      final adapter = _FakeAdapter({
        '/rest/api/2/myself': [
          (req) => _json(401, {
                'errorMessages': ['Token expired']
              }),
        ],
      });
      final c = JiraClient(
        baseUrl: 'https://jira.example.com',
        token: 'bad',
        dio: Dio()..httpClientAdapter = adapter,
        maxRetries: 0,
      );
      expect(() => c.ping(), throwsA(isA<AuthExpired>()));
    });

    test('5xx retried up to 3 times then ServerError', () async {
      final adapter = _FakeAdapter({
        '/rest/api/2/myself': [
          (req) => _json(500, {'errorMessages': ['boom']}),
          (req) => _json(500, {'errorMessages': ['boom']}),
          (req) => _json(500, {'errorMessages': ['boom']}),
          (req) => _json(500, {'errorMessages': ['boom']}),
        ],
      });
      final c = JiraClient(
        baseUrl: 'https://jira.example.com',
        token: 'tok',
        dio: Dio()..httpClientAdapter = adapter,
        // small max for test speed
        maxRetries: 0,
      );
      expect(() => c.ping(), throwsA(isA<ServerError>()));
    });

    test('Bearer header is set on PAT mode', () async {
      RequestOptions? captured;
      final adapter = _FakeAdapter({
        '/rest/api/2/myself': [
          (req) {
            captured = req;
            return _json(200, {'name': 'erik'});
          }
        ],
      });
      final c = JiraClient(
        baseUrl: 'https://jira.example.com',
        token: 'pat-xyz',
        dio: Dio()..httpClientAdapter = adapter,
      );
      await c.ping();
      expect(captured!.headers['Authorization'], 'Bearer pat-xyz');
    });

    test('Basic header set on Basic mode', () async {
      RequestOptions? captured;
      final adapter = _FakeAdapter({
        '/rest/api/2/myself': [
          (req) {
            captured = req;
            return _json(200, {'name': 'erik'});
          }
        ],
      });
      final c = JiraClient(
        baseUrl: 'https://jira.example.com',
        token: 'pw',
        username: 'erik',
        authMode: JiraAuthMode.basic,
        dio: Dio()..httpClientAdapter = adapter,
      );
      await c.ping();
      final expected =
          'Basic ${base64.encode(utf8.encode('erik:pw'))}';
      expect(captured!.headers['Authorization'], expected);
    });
  });
}
