import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';

/// Authentication mode for Jira Server / Data Center.
enum JiraAuthMode { pat, basic }

// ---------------------------------------------------------------------------
// Error hierarchy
// ---------------------------------------------------------------------------

/// Base class for all Jira client errors.
sealed class JiraException implements Exception {
  final String message;
  final int? statusCode;
  final Object? cause;
  const JiraException(this.message, {this.statusCode, this.cause});

  @override
  String toString() =>
      '$runtimeType(status=$statusCode, msg=$message${cause == null ? '' : ', cause=$cause'})';
}

/// 401 — PAT expired or invalid. UI must prompt re-login.
class AuthExpired extends JiraException {
  const AuthExpired(super.message, {super.cause}) : super(statusCode: 401);
}

/// 403 — permissions missing.
class Forbidden extends JiraException {
  const Forbidden(super.message, {super.cause}) : super(statusCode: 403);
}

/// 404 — resource missing.
class NotFound extends JiraException {
  const NotFound(super.message, {super.cause}) : super(statusCode: 404);
}

/// 400 / 422 — Jira rejected payload. `fieldErrors` maps field id → message.
class JiraValidationError extends JiraException {
  final Map<String, String> fieldErrors;
  final List<String> errorMessages;
  JiraValidationError(
    super.message, {
    this.fieldErrors = const {},
    this.errorMessages = const [],
    super.cause,
    int? statusCode,
  }) : super(statusCode: statusCode ?? 400);
}

/// 5xx or exhausted retries.
class ServerError extends JiraException {
  const ServerError(super.message, {super.statusCode, super.cause});
}

/// Timeout / IO / connectivity failure.
class NetworkError extends JiraException {
  const NetworkError(super.message, {super.cause}) : super(statusCode: null);
}

// ---------------------------------------------------------------------------
// Client
// ---------------------------------------------------------------------------

/// Low-level Jira Server / Data Center REST client.
///
/// Adds three interceptors: auth header injection, retry with exponential
/// backoff (respecting `Retry-After`), and optional request/response logging
/// for debug builds only.
class JiraClient {
  final Dio dio;
  final String baseUrl;
  String _token;
  JiraAuthMode _authMode;
  final String? username;
  final bool debug;
  final int maxRetries;

  /// True when [baseUrl] points at Atlassian Cloud (`*.atlassian.net`).
  /// Cloud removed the v2 GET search endpoint in 2024 and serves only
  /// v3 enhanced search (POST /rest/api/3/search/jql with cursor paging).
  /// DC keeps v2 classic; we use `baseUrl` as a cheap heuristic.
  bool get isCloud {
    final lower = baseUrl.toLowerCase();
    return lower.contains('.atlassian.net') || lower.contains('.jira-dev.com');
  }

  JiraClient({
    required this.baseUrl,
    required String token,
    JiraAuthMode authMode = JiraAuthMode.pat,
    this.username,
    this.debug = false,
    this.maxRetries = 3,
    Dio? dio,
  })  : _token = token,
        _authMode = authMode,
        dio = dio ?? Dio() {
    this.dio.options.baseUrl = _normalizeBase(baseUrl);
    this.dio.options.connectTimeout = const Duration(seconds: 15);
    this.dio.options.receiveTimeout = const Duration(seconds: 30);
    this.dio.options.sendTimeout = const Duration(seconds: 30);
    this.dio.options.headers['Accept'] = 'application/json';
    this.dio.options.headers['Content-Type'] = 'application/json';

    // Order matters: auth first (before logging), retry last (outermost).
    this.dio.interceptors.add(_authInterceptor());
    if (debug) this.dio.interceptors.add(_loggingInterceptor());
    this.dio.interceptors.add(_retryInterceptor());
  }

  static String _normalizeBase(String url) {
    var u = url.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }

  /// Update credentials at runtime (e.g., after user re-enters PAT).
  void updateAuth({String? token, JiraAuthMode? authMode}) {
    if (token != null) _token = token;
    if (authMode != null) _authMode = authMode;
  }

  InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(onRequest: (options, handler) {
      options.headers['Authorization'] = _authHeader();
      handler.next(options);
    });
  }

  String _authHeader() {
    switch (_authMode) {
      case JiraAuthMode.pat:
        return 'Bearer $_token';
      case JiraAuthMode.basic:
        final user = username ?? '';
        final raw = '$user:$_token';
        return 'Basic ${base64.encode(utf8.encode(raw))}';
    }
  }

  InterceptorsWrapper _loggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (o, h) {
        // ignore: avoid_print
        print('[jira] → ${o.method} ${o.uri}');
        h.next(o);
      },
      onResponse: (r, h) {
        // ignore: avoid_print
        print('[jira] ← ${r.statusCode} ${r.requestOptions.uri}');
        h.next(r);
      },
      onError: (e, h) {
        // ignore: avoid_print
        print(
            '[jira] × ${e.response?.statusCode} ${e.requestOptions.uri} ${e.message}');
        h.next(e);
      },
    );
  }

  InterceptorsWrapper _retryInterceptor() {
    return InterceptorsWrapper(onError: (err, handler) async {
      final req = err.requestOptions;
      final attempt = (req.extra['__retry'] as int?) ?? 0;
      final status = err.response?.statusCode;
      final retriable = _isRetriable(err, status);
      if (!retriable || attempt >= maxRetries) {
        return handler.next(err);
      }

      final delay = _computeDelay(attempt, err.response?.headers);
      await Future<void>.delayed(delay);
      req.extra['__retry'] = attempt + 1;
      try {
        final resp = await dio.fetch<dynamic>(req);
        return handler.resolve(resp);
      } on DioException catch (e) {
        return handler.next(e);
      }
    });
  }

  bool _isRetriable(DioException err, int? status) {
    if (status == 429) return true;
    if (status != null && status >= 500 && status < 600) return true;
    // Connectivity / timeout errors
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      default:
        return false;
    }
  }

  Duration _computeDelay(int attempt, Headers? headers) {
    // Honor Retry-After (seconds) when present on 429.
    final ra = headers?.value('retry-after');
    if (ra != null) {
      final secs = int.tryParse(ra.trim());
      if (secs != null) {
        return Duration(seconds: math.min(secs, 30));
      }
    }
    // 1s, 2s, 4s
    final secs = 1 << attempt;
    return Duration(seconds: secs);
  }

  // -----------------------------------------------------------------------
  // Public endpoints
  // -----------------------------------------------------------------------

  /// GET /rest/api/2/myself — connection test. Returns the JSON body.
  Future<Map<String, dynamic>> ping() async {
    final resp = await _get('/rest/api/2/myself');
    return _asMap(resp.data);
  }

  /// GET /rest/api/2/project
  Future<List<Map<String, dynamic>>> getProjects() async {
    final resp = await _get('/rest/api/2/project');
    final data = resp.data;
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return const [];
  }

  /// GET /rest/api/2/field — field catalogue (for setup autocomplete).
  Future<List<Map<String, dynamic>>> getFields() async {
    final resp = await _get('/rest/api/2/field');
    final data = resp.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    return const [];
  }

  /// User search for the assignee picker.
  ///
  /// When [projectKey] is given we use the assignable-search endpoint —
  /// it accepts an empty query and returns members of the project, so
  /// the picker can show a default list as soon as the cell is focused.
  /// Without a project we fall back to the global user search, which
  /// requires at least one character.
  ///
  /// Cloud and DC use the same paths but slightly different query
  /// parameter names (`query` vs `username`).
  Future<List<Map<String, dynamic>>> searchUsers(
    String q, {
    String? projectKey,
  }) async {
    final useAssignable = projectKey != null && projectKey.isNotEmpty;
    final path = useAssignable
        ? (isCloud
            ? '/rest/api/3/user/assignable/search'
            : '/rest/api/2/user/assignable/search')
        : (isCloud
            ? '/rest/api/3/user/search'
            : '/rest/api/2/user/search');
    final query = <String, dynamic>{'maxResults': 20};
    if (useAssignable) {
      query['project'] = projectKey;
      query[isCloud ? 'query' : 'username'] = q.isEmpty
          ? (isCloud ? '' : '.') // DC needs at least one char
          : q;
    } else {
      if (q.trim().isEmpty) return const [];
      query[isCloud ? 'query' : 'username'] = q;
    }
    try {
      final resp = await _get(path, query: query);
      final data = resp.data;
      if (data is List) return data.cast<Map<String, dynamic>>();
    } catch (_) {
      // Best-effort: suggestions just disappear on failure.
    }
    return const [];
  }

  /// JQL search. Routes to:
  /// - Cloud → POST /rest/api/3/search/jql (cursor paging via [nextPageToken])
  /// - DC    → GET /rest/api/2/search (offset paging via [startAt])
  ///
  /// `fields` is a comma-separated list (v2 native; we split for v3).
  /// Repository should pass `nextPageToken` from the previous page when
  /// running on Cloud; on DC it is ignored.
  Future<JiraSearchPage> search({
    required String jql,
    int startAt = 0,
    int maxResults = 100,
    String? fields,
    String? expand,
    String? nextPageToken,
  }) async {
    if (isCloud) {
      return _searchV3Enhanced(
        jql: jql,
        maxResults: maxResults,
        fields: fields,
        nextPageToken: nextPageToken,
      );
    }
    return _searchV2Classic(
      jql: jql,
      startAt: startAt,
      maxResults: maxResults,
      fields: fields,
      expand: expand,
    );
  }

  Future<JiraSearchPage> _searchV2Classic({
    required String jql,
    required int startAt,
    required int maxResults,
    String? fields,
    String? expand,
  }) async {
    final query = <String, dynamic>{
      'jql': jql,
      'startAt': startAt,
      'maxResults': maxResults,
    };
    if (fields != null && fields.isNotEmpty) query['fields'] = fields;
    if (expand != null && expand.isNotEmpty) query['expand'] = expand;

    final resp = await _get('/rest/api/2/search', query: query);
    final body = _asMap(resp.data);
    final issues =
        ((body['issues'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final total = (body['total'] as num?)?.toInt() ?? issues.length;
    return JiraSearchPage(
      issues: issues,
      startAt: (body['startAt'] as num?)?.toInt() ?? startAt,
      maxResults: (body['maxResults'] as num?)?.toInt() ?? maxResults,
      total: total,
    );
  }

  Future<JiraSearchPage> _searchV3Enhanced({
    required String jql,
    required int maxResults,
    String? fields,
    String? nextPageToken,
  }) async {
    final body = <String, dynamic>{
      'jql': jql,
      'maxResults': maxResults,
    };
    if (fields != null && fields.isNotEmpty) {
      body['fields'] = fields
          .split(',')
          .map((f) => f.trim())
          .where((f) => f.isNotEmpty)
          .toList();
    }
    if (nextPageToken != null && nextPageToken.isNotEmpty) {
      body['nextPageToken'] = nextPageToken;
    }
    final resp = await _post('/rest/api/3/search/jql', body: body);
    final data = _asMap(resp.data);
    final issues =
        ((data['issues'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final isLast = data['isLast'] == true;
    final tokenOut = data['nextPageToken']?.toString();
    return JiraSearchPage(
      issues: issues,
      startAt: 0,
      maxResults: maxResults,
      total: -1,
      nextPageToken: tokenOut,
      isLast: isLast,
    );
  }

  /// GET /rest/api/2/issue/{key}
  Future<Map<String, dynamic>> getIssue(String key, {String? expand}) async {
    final query = <String, dynamic>{'fields': '*all,-comment'};
    if (expand != null && expand.isNotEmpty) query['expand'] = expand;
    final resp = await _get('/rest/api/2/issue/$key', query: query);
    return _asMap(resp.data);
  }

  /// GET /rest/api/2/issue/{key}/editmeta
  Future<Map<String, dynamic>> getEditMeta(String key) async {
    final resp = await _get('/rest/api/2/issue/$key/editmeta');
    return _asMap(resp.data);
  }

  /// PUT /rest/api/2/issue/{key} with `{ "fields": {...} }`.
  Future<void> editIssue(String key, Map<String, dynamic> fields) async {
    await _put('/rest/api/2/issue/$key', body: {'fields': fields});
  }

  /// POST /rest/api/2/issue — returns newly created issue JSON.
  Future<Map<String, dynamic>> createIssue(Map<String, dynamic> fields) async {
    final resp = await _post('/rest/api/2/issue', body: {'fields': fields});
    return _asMap(resp.data);
  }

  /// GET /rest/api/2/issue/{key}/transitions
  Future<List<Map<String, dynamic>>> getTransitions(String key) async {
    final resp = await _get('/rest/api/2/issue/$key/transitions');
    final body = _asMap(resp.data);
    final tr = (body['transitions'] as List?) ?? const [];
    return tr.cast<Map<String, dynamic>>();
  }

  /// POST /rest/api/2/issue/{key}/transitions
  Future<void> transitionIssue(String key, String transitionId,
      {Map<String, dynamic>? fields}) async {
    final body = <String, dynamic>{
      'transition': {'id': transitionId},
    };
    if (fields != null && fields.isNotEmpty) body['fields'] = fields;
    await _post('/rest/api/2/issue/$key/transitions', body: body);
  }

  /// PUT /rest/agile/1.0/issue/rank
  ///
  /// Reorder issues using the Agile/board "Rank" custom field. At least
  /// one of [rankBeforeIssue] or [rankAfterIssue] must be provided —
  /// the listed [keys] are placed adjacent to that anchor.
  ///
  /// Requires a Scrum/Kanban board to be present (Cloud Team-managed
  /// Scrum auto-creates one). Falls through with a JiraException on
  /// instances without a board so callers can downgrade gracefully.
  Future<void> rankIssues({
    required List<String> keys,
    String? rankBeforeIssue,
    String? rankAfterIssue,
  }) async {
    final body = <String, dynamic>{'issues': keys};
    if (rankBeforeIssue != null) body['rankBeforeIssue'] = rankBeforeIssue;
    if (rankAfterIssue != null) body['rankAfterIssue'] = rankAfterIssue;
    await _put('/rest/agile/1.0/issue/rank', body: body);
  }

  // -----------------------------------------------------------------------
  // Internals
  // -----------------------------------------------------------------------

  Future<Response<dynamic>> _get(String path,
      {Map<String, dynamic>? query}) async {
    try {
      return await dio.get<dynamic>(path, queryParameters: query);
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  Future<Response<dynamic>> _post(String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await dio.post<dynamic>(path, data: body);
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  Future<Response<dynamic>> _put(String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await dio.put<dynamic>(path, data: body);
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.isNotEmpty) {
      final parsed = jsonDecode(data);
      if (parsed is Map) return Map<String, dynamic>.from(parsed);
    }
    return <String, dynamic>{};
  }

  JiraException _translate(DioException e) {
    final status = e.response?.statusCode;
    final body = e.response?.data;

    // Timeouts / connectivity
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkError(e.message ?? 'Network error', cause: e);
      default:
        break;
    }

    if (status == 401) {
      return AuthExpired(_extractMessage(body, 'Unauthorized'), cause: e);
    }
    if (status == 403) {
      return Forbidden(_extractMessage(body, 'Forbidden'), cause: e);
    }
    if (status == 404) {
      return NotFound(_extractMessage(body, 'Not found'), cause: e);
    }
    if (status != null && status >= 400 && status < 500) {
      final fieldErrors = <String, String>{};
      final errorMessages = <String>[];
      if (body is Map) {
        final fe = body['errors'];
        if (fe is Map) {
          fe.forEach((k, v) {
            fieldErrors[k.toString()] = v?.toString() ?? '';
          });
        }
        final em = body['errorMessages'];
        if (em is List) {
          errorMessages.addAll(em.map((e) => e?.toString() ?? '').toList());
        }
      }
      return JiraValidationError(
        _extractMessage(body, 'Jira validation error'),
        fieldErrors: fieldErrors,
        errorMessages: errorMessages,
        statusCode: status,
        cause: e,
      );
    }
    if (status != null && status >= 500) {
      return ServerError(_extractMessage(body, 'Server error'),
          statusCode: status, cause: e);
    }
    return NetworkError(e.message ?? 'Unknown error', cause: e);
  }

  String _extractMessage(dynamic body, String fallback) {
    if (body is Map) {
      final em = body['errorMessages'];
      if (em is List && em.isNotEmpty) return em.join('; ');
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        return errors.entries.map((e) => '${e.key}: ${e.value}').join('; ');
      }
    }
    if (body is String && body.isNotEmpty) return body;
    return fallback;
  }
}

/// Page of search results. Carries both v2 (offset/total) and v3
/// (cursor/isLast) paging signals so the repository can iterate either way.
class JiraSearchPage {
  final List<Map<String, dynamic>> issues;
  final int startAt; // v2 only; v3 returns 0
  final int maxResults;
  final int total; // v2 only; -1 if unknown (v3 enhanced)
  final String? nextPageToken; // v3 only
  final bool isLast; // v3 only; v2 derives from total
  const JiraSearchPage({
    required this.issues,
    required this.startAt,
    required this.maxResults,
    required this.total,
    this.nextPageToken,
    this.isLast = false,
  });

  bool get hasMore {
    if (nextPageToken != null && nextPageToken!.isNotEmpty) return true;
    if (isLast) return false;
    if (total < 0) return false;
    return startAt + issues.length < total;
  }
}
