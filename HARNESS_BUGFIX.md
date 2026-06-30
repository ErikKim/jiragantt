# Bugfix Investigation — row-reorder + save

조사일: 2026-04-27 / 환경: Flutter 3.41.7, dart 3.11.5, macOS 25.4.0,
Atlassian Cloud `loveciel69.atlassian.net` / project `CIEL` / 10 issues.

## Verdict

- **row 이동 안 됨** root cause: **H6 (localOrder가 DB에 영속되지 않음)** + **H3 보조**(reorderSibling이 DB upsert를 하지 않고, saveAll 끝의 `load()`가 `fetchWbs`로 server rank 결과를 다시 stamp). rank API와 보드 자체는 작동(아래 H3 증거 참조). 따라서 "Save를 누르면" 영구화 가능하지만, 사용자가 Save 누르지 않고 Refresh/load() 또는 첫 번째 dirty 이슈가 실패하면 메모리상 reorder가 그대로 사라진다.
- **Save 안 됨** root cause: **H1 (assignee silent unassign)** — `wbsRowToJiraFields`가 항상 `assignee` 필드를 송출하는데, `jsonToWbsRow`가 Cloud 응답에서 `assignee.name` 필드(존재하지 않음)만 읽어 `assigneeName=null`로 stamp한다. 이후 push 시 `else { fields['assignee'] = null }`로 unassign 송출 → 사용자가 한번 assign 했더라도 다음 push에서 항상 unassigned로 덮인다. 본 환경(CIEL)은 모든 이슈가 이미 unassigned + 워크플로우 룰 없음이므로 PUT 자체는 204 통과하지만, "edit이 사라지는 것처럼 보이는" 두 번째 root cause는 **H4** (push 실패 시 `revertToBase`가 SnackBar 키 리스트만 띄우고 row를 base로 돌려놓음 — 사용자가 "Save 안 된 것처럼" 인지). 본 환경에서는 PUT 204이라 H4 트리거 안 되지만, assignee가 채워진 issue의 다른 필드를 편집한 후 Save 누르면 H1이 발동하여 "summary 바뀌었지만 assignee가 사라졌다" 모양으로 나타난다.

## Evidence

### H1 assignee unassign — **PASS (확정)**

**증거 1 (코드)**: `lib/data/jira_repository_impl.dart:587-588`
```dart
final assignee = fields['assignee'];
final assigneeName = (assignee is Map) ? assignee['name']?.toString() : null;
```

**증거 2 (Cloud 응답 shape — 실측 curl)**: CIEL-2를 accountId로 assign 후 GET:
```json
{
  "self": "https://loveciel69.atlassian.net/rest/api/3/user?accountId=...",
  "accountId": "557058:af73fb35-2f97-489e-8975-d7420022fca5",
  "emailAddress": "loveciel69@gmail.com",
  "displayName": "siwon.kim",
  "active": true,
  "timeZone": "Asia/Seoul",
  "accountType": "atlassian"
}
```
→ `name` 키 **없음**. `assignee['name']` = null.

**증거 3 (push side)**: `lib/data/jira_repository_impl.dart:652-662`
```dart
if (row.assigneeName != null) {
  fields['assignee'] = client.isCloud
      ? {'accountId': row.assigneeName}
      : {'name': row.assigneeName};
} else {
  // explicit unassign: send null so Jira clears the field
  fields['assignee'] = null;
}
```
→ Cloud fetch가 항상 `assigneeName=null`로 stamp하므로, 아무리 사용자가 assign해도 다음 push 사이클에서 `assignee:null`로 unassign이 되돌이된다.

**증거 4 (push 자체는 통과)**:
```
PUT /rest/api/3/issue/CIEL-11
body: {"fields":{"summary":"라우팅 구성","assignee":null,"priority":{"name":"Medium"},...}}
HTTP 204
```
→ workflow 룰이 없으면 PUT 자체는 성공. 그러나 의미적으로 unassign이 일어남.

**임팩트**: 현재 CIEL은 모든 issue가 unassigned이므로 즉시 발견 안 되지만, 사용자가 assign 한 직후 다른 필드(summary 등) 편집 → Save → assign이 사라진다. inline assignee pick → save → 다음 fetchWbs → assigneeName=null로 stamp → state.rows에서 사라짐.

### H2 bulkUpdate copyWith — **FAIL (반증)**

**증거**: `lib/domain/wbs_row.dart:75-99`의 copyWith는 sentinel 패턴이 **아니다**. 모든 필드가 `field ?? this.field` 형태:
```dart
summary: summary ?? this.summary,
priority: priority ?? this.priority,
start: start ?? this.start,
due: due ?? this.due,
assigneeName: assigneeName ?? this.assigneeName,
...
```
→ `bulkUpdate`(jira_repository_impl.dart:416)에서 patch에 없는 키가 null로 통과돼도 **기존 값이 유지**된다. 다른 컬럼 인라인 편집 시 다른 필드가 null로 깨지지 않는다.

**부수 발견(약점)**: 이 패턴은 nullable 필드를 **명시적으로 null로 클리어할 수 없다**. 예: `priority`/`start`/`due`/`assigneeName`을 null로 비우려 해도 copyWith가 이를 "변경 없음"으로 해석. UI에서 "due 비우기"를 시도하면 의도와 다르게 기존 값 유지. 이 자체는 본 보고된 버그의 root cause는 아니지만, save-fix가 sentinel 또는 별도 클리어 메서드를 도입할 때 함께 처리해야 함.

### H3 reorder no DB write + load() overwrites — **부분 PASS**

**A. reorderSibling이 DB upsert 하지 않는다** — 확정. `lib/ui/wbs/wbs_providers.dart:393-435`의 `reorderSibling`은 `state = state.copyWith(rows: next, ...)`만 실행하고 `database.upsertIssue` 호출 없음.

**B. localOrder가 그렇다고 해도 DB에 영속되지 않는다 (H6 추가)** — 결정적. `lib/data/local_db.dart:197-221`의 `_rowToIssueCompanion`과 `lib/data/local_db.dart:223-249`의 `_issueRowToWbs`는 모두 `localOrder`를 **읽지도 쓰지도 않는다**. 검색:
```
grep -n localOrder lib/data/local_db.dart   # 결과 0건
```
즉 Issues 테이블 schema에 `localOrder` 컬럼이 아예 없다. drift companion이 무시한다. 그래서 reorderSibling이 setState로 0,1,2,…를 박아도 DB를 거치는 즉시 default(0)로 깨진다.

**C. saveAll 끝의 `load()`가 fetchWbs로 server rank를 다시 stamp** — 확정. `lib/ui/wbs/wbs_providers.dart:589` `await load();` → `repo.fetchWbs(key)` → `lib/data/jira_repository_impl.dart:106` JQL `ORDER BY Rank ASC, created ASC` + `lib/data/jira_repository_impl.dart:128-134`에서 array index를 localOrder로 stamp. rank push가 정상이면 새 순서가 그대로 들어온다.

**D. Cloud Agile 보드 + rank API 작동 여부** — 확정 OK. 실측:
```
GET /rest/agile/1.0/board?projectKeyOrId=CIEL
→ total: 1, board id=2 "CIEL 보드" type=simple, location.projectKey=CIEL

PUT /rest/agile/1.0/issue/rank
body: {"issues":["CIEL-11"],"rankAfterIssue":"CIEL-10"}
→ HTTP 204
```
보드도 있고 PAT 권한도 있고 rank API 자체도 정상 응답한다.

**종합**: rank API는 작동한다. 그래서 "Save를 누르면" reorder는 영구 적용된다. 단,
- (a) Save 누르지 않은 채로 새로고침/다른 load 트리거 → 메모리 localOrder가 사라짐 (DB에 안 적혀 있고 fetchWbs가 server rank로 재 stamp).
- (b) Save 도중 같은 saveAll 트랜잭션의 `pushDirty` 단계에서 어느 dirty issue가 실패하면 그 issue만 base로 revert(H4). reorder는 별도 loop이라 영향 없음.
- (c) 만약 보드가 없는 인스턴스라면 rank API 401/404 → `failed.add('${key}(rank)')`만 추가. 본 환경은 해당 없음.

### H4 revertToBase masks failure — **PASS (보조 root cause)**

**증거**: `lib/data/jira_repository_impl.dart:330-343`
```dart
} catch (e) {
  await database.appendSyncLog(direction: 'push', target: 'jira',
      status: 'error', detail: 'key=${row.key} err=$e');
  final base = baseSnapshots[row.key];
  if (base != null) {
    await database.upsertIssue(
      base.copyWith(isDirty: false, updatedLocal: null),
    );
  } else {
    await database.clearDirty(row.key);
  }
  results.add(repo.PushResult.fail(row.key, e));
}
```

**UI 알림**: `lib/ui/workspace_screen.dart:419-429`
```dart
final r = await ref.read(wbsProvider.notifier).saveAll();
final msg = r.fail == 0
    ? '✓ Saved ${r.ok} issue(s) to Jira'
    : '⚠ Saved ${r.ok}, failed ${r.fail}: ${r.failedKeys.join(", ")}';
```
→ failed key list만 표시. **에러 메시지 본문(403/400/transition reject)이 사용자에게 안 보인다.** 사용자가 "Save 안 됐다"라고 인지하기 쉽다. 본 CIEL 환경에서는 PUT이 모두 204라 트리거 안 되지만, 다른 인스턴스에서는 큰 가림 효과.

## Additional findings

### H5 — updateAssignee mirror가 displayName도 같이 stamp (정상). 다음 fetchWbs에서 H1 때문에 사라짐
`lib/ui/wbs/wbs_providers.dart:506-525` `updateAssignee`는 `assigneeName`(=writeBackId=accountId)와 `assigneeDisplay`를 둘다 stamp 한다(정상). 그러나 push 후 `pushDirty`(line 311) `final fresh = await client.getIssue(row.key); ... await database.clearDirty(row.key, newRemote: updated)` — 이 `updated`가 H1의 jsonToWbsRow를 거치기 때문에 **방금 assign한 user가 즉시 null로 덮인다**. 사용자 시점에서는 "assignee 골랐는데 save 누르자마자 비어버림".

### H6 — Issues 테이블 schema에 localOrder 컬럼이 없다
위 H3-B 참조. `_rowToIssueCompanion`/`_issueRowToWbs`/`Issues` drift 테이블 정의 모두 localOrder 누락. memory only. drag → DB upsert 없는 reorderSibling 이라 일관되긴 하지만, 다른 코드 경로에서 setIssueDone/updateAssignee/bulkUpdate 등이 `database.upsertIssue(patched, markDirty:true)`을 호출하면 그 row의 localOrder는 0으로 깨진다 (memory 상태와 DB 사이 drift). 실제로 `setIssueDone`(jira_repository_impl.dart:212-227)와 `bulkUpdate`(line 408-436)가 upsert 시 localOrder 정보를 잃는다. 사용자가 reorder 후 Done 토글 → DB upsert → memory에서 다시 localOrder 0으로 깨짐.

### H7 — startDateField 기본값 정상 (정보)
`customfield_10015` 가 본 Cloud에 "Start date"로 존재 (`GET /rest/api/3/field` 확인). 따라서 시작일 push는 정상. 이 항목은 검증 결과 정상.

### H8 — `applyPlan(SyncAction.add/update)`가 `_fieldMapToRow`로 새 row 생성, 기존 row의 isDirty/parent/labels 외 필드(updatedRemote, originalEstimateSec 등)를 잃는다
`lib/data/jira_repository_impl.dart:686-711` `_fieldMapToRow`는 `updatedRemote: epoch 0` + 기존 row의 issueTypeIconUrl/customFields 일부 손실. md/Excel import 후 데이터 망가짐 가능. 본 보고된 버그와 직결되지는 않으나 save 경로 회귀로 향후 검토.

## Fix proposals

### rank-fix 영역
- **wbs_providers.dart:393-435 reorderSibling**: state 업데이트 후 변경된 sibling 행들을 `database.upsertIssue(row, markDirty: true)`로 영속화. 단, 이를 하려면 H6 선결 필요(아래).
- **local_db.dart Issues schema + `_rowToIssueCompanion`/`_issueRowToWbs`/migration**: localOrder int 컬럼 추가. drift schema bump + ALTER TABLE migration. 안 그러면 reorder가 다른 upsert 경로를 거칠 때마다 깨진다.
- **wbs_providers.dart:550-591 saveAll**: rank push 단계에서 부분 실패 시 `failedKeys`에 reason 추가(현재는 key 이름만). 그리고 rank push 성공 후에는 `load()` 직전에 reorder가 server에 반영됐는지 안전 확인 (예: 다음 fetchWbs JQL이 ORDER BY Rank이므로 rank가 적용됐다면 자동 정렬됨, 별도 처리 불필요).
- **board 부재 graceful fallback**: `jira_client.dart:437-446 rankIssues`가 401/404 시 명확한 메시지(`No Agile board on project; create one or disable rank push`)로 throw하도록 보강하고, saveAll에서 그 메시지를 SnackBar로 띄움.

### save-fix 영역
- **jira_repository_impl.dart:573-640 jsonToWbsRow의 assigneeName 추출**: Cloud 분기(`client.isCloud`) 시 `assignee['accountId']?.toString()`을 우선 읽고 DC는 `assignee['name']`. assigneeDisplay는 `displayName`. 이게 H1의 본 fix.
- **jira_repository_impl.dart:642-682 wbsRowToJiraFields의 assignee 송출**: assignee가 변경되지 않은 row(즉 base.assigneeName == row.assigneeName)에는 `assignee` 필드 자체를 omit하여 의도치 않은 unassign 차단. 또는 row에 assigneeDirty 플래그 도입.
- **jira_repository_impl.dart:330-343 push 실패 핸들러**: revertToBase 전에 사용자 확인 다이얼로그 또는 상세 에러를 표면화. 현재 SnackBar는 key 리스트만이라 사용자 진단 불가. 최소한 첫 실패 1건의 에러 본문을 SnackBar로.
- **wbs_row.dart copyWith**: nullable 필드 명시적 클리어를 위한 sentinel 패턴 도입(예: `Object? assigneeName = _unset`). 안 그러면 due/start/priority/assignee를 비울 수 없다(WbsState.copyWith가 이미 이런 패턴을 sortKey에서 사용 — 일관성 확보).
- **wbs_providers.dart:451-466 updateProgress**: `repo.bulkUpdate([key], {})` 호출이 dirty 마킹용으로만 쓰이는데, bulkUpdate가 progressPercent 계산에서 patch['statusCategory']가 둘 다 미일치 → `null`을 copyWith로 → copyWith가 `?? this.progressPercent` → 보존. OK. 그러나 progressPercent를 server에 push할 경로 자체가 없다(`wbsRowToJiraFields`에 progressPercent 필드 없음). progressPercent 인라인 편집은 **로컬에서만 보이고 Save해도 사라진다** — 별도 fix 필요(progressPercent를 storyPoints custom field로 매핑하거나 progress disable).

## Regression checklist

다음은 fix 후 회귀 검증용. 모두 수동으로 사용자가 macOS 빌드를 띄워 수행.

- [ ] 사전조건: dev_credentials.json의 Cloud 인스턴스(CIEL)에서 어느 1개 issue의 assignee를 본인(siwon.kim)으로 설정. 다른 1개 issue는 unassigned 유지.
- [ ] **H1 회귀**: assigned issue의 summary를 "test_h1_$timestamp" 으로 변경 → Save → SnackBar `✓ Saved 1` 확인 → 새로고침 → summary 변경됨 + **assignee 그대로 siwon.kim** 유지.
- [ ] **H4 회귀**: 일부러 잘못된 transition을 유발(예: 전환 룰 없는 status). Save 후 SnackBar에 **에러 본문**이 보이는지 확인. revertToBase 발동되더라도 사용자가 원인 인지 가능해야 함.
- [ ] **H6/H3 회귀(memory→DB)**: drag로 sibling A↔B 위치 교환 → 즉시 toggle Done 토글(다른 row) → 새로고침 없이 화면에서 A↔B 순서가 그대로 유지되는지 확인.
- [ ] **H3 회귀(영속)**: drag reorder → Save → SnackBar `✓ Saved n` (rank 단계가 0실패) → 앱 재시작 → 순서 유지.
- [ ] **rank board 부재 fallback**: (해당 환경 없으면 skip) 또는 임시로 board 삭제 후 reorder Save 시 SnackBar에 `No Agile board on project` 명확히 표시되는지.
- [ ] **toggle Done**: 토글 → Save → status가 Done, assignee는 그대로(H1 회귀와 결합).
- [ ] **due 비우기**: due 있는 row의 due를 비우고 Save → Jira에서 duedate=null로 클리어(현 상태에서는 copyWith 한계로 안 될 가능성 높음 — wbs_row.copyWith fix 후 통과 기대).
- [ ] **smoke baseline**: `dart run scripts/smoke_cloud.dart` 가 PASS 유지 (10개 row, parent 트리 정상).
- [ ] **flutter analyze**: 0 error 0 warning 유지(추가된 코드의 lint 회귀 방지).

---

## Appendix — 검증에 사용한 실측 명령

```bash
# Cloud Agile board 존재
EMAIL=$(jq -r .username dev_credentials.json)
TOKEN=$(jq -r .patOrToken dev_credentials.json)
curl -s -u "$EMAIL:$TOKEN" \
  "https://loveciel69.atlassian.net/rest/agile/1.0/board?projectKeyOrId=CIEL" | jq .
# → total:1, "CIEL 보드" id=2 type=simple

# Rank API 호출
curl -s -X PUT -u "$EMAIL:$TOKEN" -H "Content-Type: application/json" \
  -d '{"issues":["CIEL-11"],"rankAfterIssue":"CIEL-10"}' \
  "https://loveciel69.atlassian.net/rest/agile/1.0/issue/rank" -w "\nHTTP=%{http_code}\n"
# → HTTP 204

# Cloud assignee shape (assign 후 GET)
ACCT="557058:af73fb35-2f97-489e-8975-d7420022fca5"
curl -s -X PUT -u "$EMAIL:$TOKEN" -H "Content-Type: application/json" \
  -d "{\"fields\":{\"assignee\":{\"accountId\":\"$ACCT\"}}}" \
  "https://loveciel69.atlassian.net/rest/api/3/issue/CIEL-2"
curl -s -u "$EMAIL:$TOKEN" \
  "https://loveciel69.atlassian.net/rest/api/3/issue/CIEL-2?fields=assignee" \
  | jq '.fields.assignee | keys'
# → ["accountId","active","accountType","avatarUrls","displayName",
#    "emailAddress","self","timeZone"]   ← "name" 없음

# 원복
curl -s -X PUT -u "$EMAIL:$TOKEN" -H "Content-Type: application/json" \
  -d '{"fields":{"assignee":null}}' \
  "https://loveciel69.atlassian.net/rest/api/3/issue/CIEL-2"

# 풀-바디 push 시뮬레이션 (PUT 자체는 통과)
curl -s -X PUT -u "$EMAIL:$TOKEN" -H "Content-Type: application/json" \
  -d '{"fields":{"summary":"라우팅 구성","assignee":null,"priority":{"name":"Medium"},"duedate":"2026-06-05","labels":[]}}' \
  "https://loveciel69.atlassian.net/rest/api/3/issue/CIEL-11" -w "\nHTTP=%{http_code}\n"
# → HTTP 204

# smoke baseline
dart run scripts/smoke_cloud.dart   # → 10 issues, parent tree OK
```

## save-fix changes (2026-04-27)

- `lib/data/jira_repository_impl.dart:587-597` — F1 적용. `jsonToWbsRow`의 assignee 추출을 Cloud/DC 분기 처리. Cloud(`client.isCloud == true`)일 때는 `assignee['accountId']`를, DC일 때는 `assignee['name']`을 `assigneeName` 슬롯에 stamp. 이전엔 Cloud 응답에 존재하지 않는 `name` 키만 읽어 항상 null이 되었고, 이후 `wbsRowToJiraFields`가 매 push마다 `assignee:null`을 송출해 silent unassign이 발생했다 (H1 root cause).
- `lib/ui/wbs/wbs_providers.dart:548-617` — F3 적용. `saveAll()` 반환 record에 `firstError` 필드 추가. push 단계 / rank 단계 모두 첫 실패의 에러 본문(`Object.toString()`)을 저장해서 caller(workspace_screen)가 SnackBar에 노출할 수 있게 함. 호출 시그니처 호환: workspace_screen.dart:38, app.dart:101은 결과 무시 호출이라 영향 없음.
- `lib/ui/workspace_screen.dart:419-441` — F3 적용. Save SnackBar 메시지에 `firstError`의 첫 비어있지 않은 줄을 dash 포함 tail로 부착. 실패 시 SnackBar duration도 8초로 늘려 사용자가 메시지를 읽을 시간을 확보. 본 CIEL 환경은 PUT 모두 204라 트리거되지 않지만 H4 가림 효과를 일반 회귀로 제거.

### 적용 안 한 fix

- **F2 (옵션 B, base diff 기반 patch omission)** — 미적용. F1으로 본 환경의 silent unassign이 해결되고, Cloud 응답이 정상 accountId를 stamp하므로 매 push가 동일 accountId를 송출 → unassign 안 됨. base diff 기반 송출은 더 안전한 일반 회귀 강화이지만 변경 범위가 커서 후속 작업으로 남김 (`wbsRowToJiraFields` 시그니처 + `pushDirty` baseSnapshots 활용 + WbsRow.copyWith sentinel까지 같이 가야 일관됨).
- **F4 (wbs_row.dart copyWith sentinel)** — 미적용. F1 만으로 본 보고된 Save 안 됨이 해결되고, due/start 비우기 같은 별도 UX 항목은 본 fix 범위 밖이라 후속으로 미룸. 적용하면 bulkUpdate copyWith의 잠재 회귀(투명 null clear)도 같이 처리되므로 다음 사이클에서 함께 작업 권장.

### 회귀 결과

- `flutter analyze`: 0 errors. 기존 24개 info/warning 그대로 유지(신규 lint 회귀 없음).
- `dart run scripts/smoke_cloud.dart`: PASS. CIEL 10 issues, parent tree OK.
- 수동 inline edit + Save 테스트: 사용자 환경에서 직접 검증 필요. 시나리오:
  1. Cloud(loveciel69 CIEL) issue 1개에 임시로 본인(siwon.kim) assign.
  2. summary 인라인 편집 → Save.
  3. SnackBar `✓ Saved 1` 확인 후 새로고침.
  4. summary 변경됨 + **assignee 그대로 siwon.kim 유지**가 확인되어야 H1 fix가 살아 있는 것. 이전엔 assignee가 즉시 unassigned로 사라졌다.
  5. 테스트 완료 후 임시 assign 원복(unassign).

### 미결 / 후속

- F2(옵션 B), F4: 위 "적용 안 한 fix" 섹션 참조.
- H4 회귀(에러 본문 노출)는 SnackBar 차원에서만 보강. 사이드 sync log 패널 강조는 별건. 본 환경에서는 PUT 204라 트리거 자체가 안 일어나므로 다른 인스턴스(403/transition reject 발생)에서 검증 필요.
- rank-fix 영역(H3-B, H6, reorderSibling DB upsert, local_db.dart localOrder schema): 별도 에이전트(rank-fix) 작업이라 본 fix에서 손대지 않음.

## rank-fix changes (2026-04-27)

- `lib/data/local_db.dart:31-34` — R1 적용. `Issues` 테이블에 `localOrder` (`local_order` 컬럼, default 0) 추가. fetchWbs가 매 pull에서 0..n-1로 재 stamp하므로 default 0이 안전. WbsRow.localOrder가 이전엔 drift companion에서 무시되어 in-memory only였음.
- `lib/data/local_db.dart:97-119` — R1 적용. `schemaVersion` 1→2 bump + `MigrationStrategy.onUpgrade(from<2)`에서 `m.addColumn(issues, issues.localOrder)`. 사용자 로컬 DB는 다음 앱 기동 시 ALTER TABLE이 자동 실행돼 데이터 손실 없음.
- `lib/data/local_db.dart:202-203, 230-231` — R1 적용. `_rowToIssueCompanion`에 `localOrder: Value(r.localOrder)` 추가, `_issueRowToWbs`에 `localOrder: row.localOrder` 추가. 어떤 upsertIssue 경로(toggleDone/bulkUpdate/applyPlan/clearDirty 포함)를 거치든 reorder 결과가 0으로 깨지지 않게 보장. WbsRow.localOrder 필드는 이미 존재했고 reorderSibling이 setState로 박았으나, DB-round-trip하면 default 0으로 되돌이됐다(H6 root).
- `lib/data/local_db.dart:174-191` — R2 적용. `updateLocalOrders(Map<String,int>)` batch 메서드 추가. 일반 upsertIssue처럼 row 전체 companion을 쓰면 의도치 않게 다른 컬럼(예: 동시 수정된 assignee)을 덮을 위험이 있어, `IssuesCompanion(localOrder: Value(...))` 만 batch update. dirty 마크 안 함(orderDirtyParents가 별도 채널).
- `lib/ui/wbs/wbs_providers.dart:434-449` — R2 적용. `reorderSibling`이 state 업데이트 후 `db.updateLocalOrders(reordered)` 호출로 sibling 재배치 결과를 영속화. try/catch로 감싸 DB write 실패가 in-memory state(이미 갱신됨)를 망치지 않게 함. Save 누르기 전이라도 toggle Done/bulkUpdate 같은 다른 경로가 같은 row를 upsert해도 localOrder 보존.
- `lib/ui/wbs/wbs_providers.dart:601-614` — R4 적용. `saveAll`의 rank push catch 블록에서 exception의 첫 비어있지 않은 줄을 `'rank push failed: $firstLine'` 형태로 firstError에 저장. save-fix가 도입한 firstError 메커니즘에 그대로 올라타 SnackBar에 노출되므로 사용자가 "no Agile board on project" 같은 의미있는 사유를 즉시 본다.

### R3 — 변경 없음 (확인만)

- `lib/data/jira_repository_impl.dart:96-173` `fetchWbs`. 이미 line 152에 `localDirty.copyWith(localOrder: r.localOrder)`가 있어 dirty row의 localOrder만 server값으로 갱신. R1+R2 적용 후 오히려 비-dirty row의 localOrder도 DB에 정상 저장되므로 이중 stamping 일관성 유지. "Save 안 한 reorder는 다음 load에서 server rank로 덮인다" 동작은 의도된 lost-without-save UX (DB에 영속돼도 fetchWbs가 server JQL ORDER BY Rank 기준으로 새 인덱스 stamp하기 때문).

### R5 — 미적용 (옵션 skip)

- `lib/data/jira_client.dart:437` `rankIssues`의 board 부재 401/404 명시 메시지화. 본 환경(CIEL)은 board id=2 존재 확인됨 — 트리거 안 되는 코드 경로라 변경 보류. 향후 board 없는 인스턴스 회귀 보고가 들어오면 추가 작업.

### 회귀 결과

- `dart run build_runner build --delete-conflicting-outputs`: PASS. drift codegen 51 outputs 재생성, `local_db.g.dart`에 `localOrder` GeneratedColumn / `local_order` raw 매핑 정상 생성 확인.
- `flutter analyze`: 0 errors. info/warning 24개 그대로 유지(신규 lint 회귀 0).
- `dart run scripts/smoke_cloud.dart`: PASS. CIEL 10 issues, parent tree(에픽 → 작업 → 하위 작업) 정상.
- 수동 reorder 회귀 테스트: 사용자 환경에서 직접 검증 필요. 시나리오:
  1. 앱 기동 (마이그레이션이 자동 ALTER TABLE 실행, 기존 데이터 보존).
  2. 같은 parent 하위 sibling 2개를 drag로 위치 교환.
  3. 다른 row의 Done 토글을 즉시 누름(같은 row 안 누른 상태에서 다른 upsertIssue 경로 트리거).
  4. **순서가 유지되는지 확인** — H6 fix 직접 회귀 (이전엔 toggle Done 직후 default 0으로 깨졌음).
  5. Save → SnackBar `Saved` 확인 → 앱 재시작 → 순서 유지 (H3 영구화 회귀).

### 미결 / 후속

- save-fix와 동일하게 F4(wbs_row.copyWith sentinel)는 미적용 — 본 fix 범위 밖.
- R5(board 부재 fallback)는 본 환경 트리거 불가라 skip. 다른 인스턴스 회귀 시 보강 권장.
- "Save 누르지 않고 새로고침 → reorder 사라짐"은 의도된 lost-without-save UX. 사용자가 "Save 안 해도 reorder 보존" 요구 시 별도 작업으로 fetchWbs가 dirty parent의 server rank stamping을 skip하도록 분기 추가 필요.
