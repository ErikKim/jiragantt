// Smoke test for JiraClient against Atlassian Cloud (CIEL project).
// Exercises: ping (auth) + paginated search via v3 enhanced API.
// Reads credentials from dev_credentials.json (gitignored).
//
// Usage: dart run scripts/smoke_cloud.dart
import 'dart:convert';
import 'dart:io';

import 'package:jiragantt/data/jira_client.dart';

Future<void> main() async {
  final credsFile = File('dev_credentials.json');
  if (!await credsFile.exists()) {
    stderr.writeln('dev_credentials.json missing');
    exit(2);
  }
  final creds = jsonDecode(await credsFile.readAsString()) as Map<String, dynamic>;

  final client = JiraClient(
    baseUrl: creds['baseUrl'] as String,
    token: creds['patOrToken'] as String,
    authMode: creds['authMode'] == 'Basic' ? JiraAuthMode.basic : JiraAuthMode.pat,
    username: creds['username'] as String?,
    debug: true,
  );

  print('=== isCloud: ${client.isCloud} ===');

  print('\n=== ping /myself ===');
  final me = await client.ping();
  print('displayName: ${me['displayName']}');
  print('emailAddress: ${me['emailAddress']}');

  print('\n=== fetch all CIEL issues (paginated) ===');
  final fields = 'summary,issuetype,parent,status,duedate,assignee,labels,updated';
  String? token;
  var startAt = 0;
  var rows = <Map<String, dynamic>>[];
  var pages = 0;
  while (true) {
    pages++;
    final page = await client.search(
      jql: 'project = "${creds['projectKey']}" ORDER BY created ASC',
      startAt: startAt,
      maxResults: 100,
      fields: fields,
      nextPageToken: token,
    );
    rows.addAll(page.issues);
    print('  page $pages: ${page.issues.length} issues, hasMore=${page.hasMore}, nextToken=${page.nextPageToken != null}');
    if (!page.hasMore) break;
    if (page.nextPageToken != null && page.nextPageToken!.isNotEmpty) {
      token = page.nextPageToken;
    } else {
      startAt += page.issues.length;
    }
    if (pages > 20) {
      stderr.writeln('runaway pagination, abort');
      exit(3);
    }
  }

  print('\n=== fetched ${rows.length} rows ===');
  for (final issue in rows) {
    final f = issue['fields'] as Map<String, dynamic>;
    final type = (f['issuetype'] as Map?)?['name'];
    final parent = (f['parent'] as Map?)?['key'];
    print('  ${issue['key']}  [$type]  parent=${parent ?? '-'}  due=${f['duedate'] ?? '-'}  ${f['summary']}');
  }

  exit(rows.isEmpty ? 1 : 0);
}
