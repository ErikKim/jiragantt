# jiragantt — Sync Protocol

This document specifies how `data/sync/*` modules and `JiraRepositoryImpl`
interact with the Jira REST API and with the local cache during pull, push,
import, and export. It is a normative companion to `ARCHITECTURE.md` §3–§5.

## 1. Authentication

| Mode | Header | When used |
|------|--------|-----------|
| PAT (default) | `Authorization: Bearer <token>` | Jira DC ≥ 8.14 |
| Basic (fallback) | `Authorization: Basic base64(user:pat)` | Older DC or per-user opt-in |

* PATs are stored in `flutter_secure_storage`. The client never logs the
  token. Logging interceptor activates only when `debug=true`.
* `401` always raises `AuthExpired`. UI must surface a re-login dialog and
  call `JiraClient.updateAuth(...)` after the user provides a new token.

## 2. Retry / backoff

Triggered for `429` and `5xx` plus connectivity errors
(`connectionTimeout`, `sendTimeout`, `receiveTimeout`, `connectionError`).

| Attempt | Delay |
|---------|-------|
| 1       | 1 s   |
| 2       | 2 s   |
| 3       | 4 s   |

* `Retry-After` (in seconds) on `429` overrides the schedule, capped at 30 s.
* `maxRetries` is configurable per client (default `3`).
* `4xx` other than `429` is **not** retried — it is mapped to a typed error
  immediately.

## 3. Error taxonomy

| Class | HTTP | Trigger |
|-------|------|---------|
| `AuthExpired`         | 401  | PAT invalid / expired |
| `Forbidden`           | 403  | Permission denied |
| `NotFound`            | 404  | Issue/project missing |
| `JiraValidationError` | 400 / 422 | `errors{}` or `errorMessages[]` from Jira; carries `fieldErrors` map |
| `ServerError`         | 5xx (after retries) | Jira down |
| `NetworkError`        | n/a  | Timeout / connection refused |

## 4. Pull pipeline

```
fetchWbsForProject(projectKey)
  ├── search(jql=project=KEY ORDER BY created ASC, fields=<computed>)
  ├── while hasMore: startAt += page.size
  ├── for each issue: jsonToWbsRow → AppDatabase.upsertIssue
  ├── AppDatabase.saveBaseSnapshot(row)        # 3-way merge base
  ├── AppDatabase.recordLastPullAt(projectKey, now)
  └── sync_log: direction=pull target=jira status=ok
```

`fields` query string is the union of:
* standard set: `summary, issuetype, status, priority, duedate,
  timeoriginalestimate, aggregateprogress, assignee, reporter, parent,
  labels, updated, description`
* `AppConfig.fieldMapping.startDate`
* `AppConfig.fieldMapping.epicLink`
* every `AppConfig.customColumns[].jiraFieldId`

## 5. Push pipeline

```
pushDirty()
  for each row in AppDatabase.dirtyIssues():
    try:
      client.editIssue(row.key, wbsRowToJiraFields(row))
      remote = client.getIssue(row.key)
      AppDatabase.clearDirty(row.key, newRemote=remote)
      AppDatabase.saveBaseSnapshot(remote)
      sync_log(push, jira, ok, key=...)
    catch e:
      sync_log(push, jira, error, key=... err=...)
      continue                           # other rows still attempted
```

Each row is an independent unit. A failure on one issue never blocks the
batch. The `sync_log` table makes the push resumable.

`status` is **never** PUT here — status changes go through
`POST /rest/api/2/issue/{key}/transitions`.

## 6. Dry-run / SyncPlan

`SyncPlanner.planPull(base, local, remote)` is pure — it does **not** call
HTTP. UI flow:

1. `client.search(...)` → `remote` map
2. `planner.planPull(base = AppDatabase.baseSnapshotsForProject, local =
   AppDatabase.issuesForProject, remote = ...)`
3. UI shows `SyncPlan` (`toAdd / toUpdate / toDelete / conflicts`)
4. User approves → repository performs the actual writes

## 7. 3-way merge matrix

`b` = base snapshot (last successful pull),
`l` = local row,
`r` = remote/incoming row (may come from Jira or from xlsx/md).

| `l vs b` | `r vs b` | `l vs r` | Action |
|----------|----------|----------|--------|
| equal    | equal    | equal    | `noop` |
| equal    | changed  | —        | `update` (apply remote) |
| changed  | equal    | —        | `update` (push local) |
| changed  | changed  | equal    | `noop` (idempotent) |
| changed  | changed  | different on disjoint fields | `update` (clean merge) |
| changed  | changed  | different on overlapping fields | `conflict` (per-field tuple) |
| absent   | absent   | present  | `add` (remote only)   |
| absent   | present  | absent   | `add` (local-only never pulled) |
| present  | present  | absent   | `delete` (gone from remote) |

For each conflict the planner records:

```dart
conflictTuples[fieldKey] = {'local': lv, 'remote': rv, 'base': bv}
```

Field keys are the flat `kPlannableFields` list plus `customFields.<jiraId>`
for each custom field.

## 8. Excel I/O

* Sheet `WBS`: header row 0 = `Key, Summary, Type, Status, Start, Due,
  Progress, Assignee, Parent` plus configured custom columns.
* Sheet `_Meta`: `projectKey, exportedAt, appVersion, fieldMappingHash`.
* Cell text equal to `(keep)` is interpreted on import as
  "do not change this field". An empty cell on import means
  "set to empty / clear".
* Header order is independent — import resolves cells by header name.
* Rows missing the `Key` column become entries in
  `ExcelImportResult.addedRows` and reach the planner as `add`.
* `exportBytes` is deterministic for a given input list, ensuring
  round-trip idempotency under tests.

## 9. Markdown I/O

* Output starts with an HTML comment carrying meta:
  `<!-- jiragantt:meta projectKey=PROJ exportedAt=ISO -->`.
* Single GFM table follows. Header columns (fixed):
  `Key | Summary | Type | Status | Start | Due | Progress | Assignee | Parent | Done`.
* `Done` cell is `[x]` iff `statusCategory == "done"` or `progressPercent >= 100`.
* Hierarchy: import ignores indentation; export indents `Summary` by
  `'  ' * depth` where depth follows `parentKey` chains.
* Key column may be a bare key (`PROJ-1`) or a markdown link
  (`[PROJ-1](https://.../browse/PROJ-1)`); both parse to `PROJ-1`.
* Importer takes the **first** pipe table block and ignores any others.
* All output uses `\n` line endings; CRLF input is normalised on import.

## 10. Atomicity & resumability

* `pushDirty()` writes to `sync_log` after every row regardless of outcome.
* On startup or user-triggered "Resume", repository may call
  `pushDirty()` again — already-cleared rows are skipped because they no
  longer have `is_dirty=1`.
* `issue_base_snapshot` is updated only on successful pull or successful push.

## 11. Forbidden behaviour

* `SyncPlanner` MUST NOT make HTTP calls.
* No write path may execute without a preceding `SyncPlan` shown to the UI.
* Custom-field IDs are read exclusively from `AppConfig`. Hard-coding
  `customfield_10015` etc. anywhere outside config is a bug.
* No background mutation of `is_dirty` on rows the user did not edit.
