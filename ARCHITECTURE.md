# jiragantt — ARCHITECTURE

> **Native-only principle**: Flutter Desktop (Skia). **WebView/Electron/Chromium 의존성 전면 금지.** 상용 간트차트 패키지(syncfusion 등) 금지. 자체 `CustomPaint` 구현 강제.
> **폴더 포터블 원칙**: 설치관리자(msi/pkg) 없음. zip 풀어 실행. `%APPDATA%` / `~/Library/Application Support` **사용 금지** — 모든 앱 상태는 실행파일 옆 `userdata/` 폴더에 저장. `path_provider.AppSupport` **사용 금지**. (⚠️ `data/`는 Windows Flutter 런타임이 `DartProject("data")`로 asset 번들에 사용하므로 앱 데이터는 반드시 `userdata/`에 둔다.)

---

## 섹션 1. 기술 스택 결정 요약 (with Why)

| 영역 | 선택 | 왜 |
|------|------|----|
| UI 프레임워크 | **Flutter 3.41.7 Desktop** (Dart 3.11.5) | Skia 네이티브 렌더링으로 웹뷰 없이 Win/macOS 단일 코드. 설치된 버전과 일치. |
| 상태관리 | **flutter_riverpod 2.x** | 컴파일 타임 DI, `ProviderScope` 기반 테스트 격리. 데스크톱 장기 세션에서 `ChangeNotifier`보다 누수 적음. |
| 로컬 DB | **drift 2.x + sqlite3_flutter_libs** | 타입 안전 쿼리, `sqlite3` 네이티브 정적 링크로 Win/macOS 동일 동작. `sqflite`는 모바일 지향이라 제외. |
| HTTP | **dio 5.x** | 인터셉터(인증/재시도/로깅) 일원화. 커스텀 필드 주입/401 재인증 흐름에 유리. |
| 보안 저장 | **flutter_secure_storage 9.x** | PAT를 OS 키체인(Windows Credential Locker / macOS Keychain)에 보관. 평문 금지. (단, 포터블 이동 시 재입력 필요 — Trade-off 명시) |
| 파일 선택 | **file_picker 8.x** | 네이티브 다이얼로그, 웹뷰 의존 없음. |
| Excel | **excel ^4.0.6** | 순정 Dart, 상용 라이선스 없음. `.xlsx` 읽기/쓰기. |
| Markdown | **markdown ^7.x** + 직접 GFM 테이블 파싱 | 라이선스 안전, 표 행 단위 양방향 변환 가능. |
| 간트차트 | **`CustomPaint` 자체 구현** | 상용 패키지(syncfusion) 배제, 드래그 수정/커스텀 컬럼 자유도. 렌더 성능은 바닥부터 제어. |
| 라우터 | **go_router 14.x** | 데스크톱 키보드 네비게이션/딥링크 통일. |
| 로깅 | **logger ^2.x** + 파일 Sink | `data/logs/app.log` 로테이션. |
| 날짜/타임존 | **intl ^0.19** | Jira `updated` ISO-8601 파싱/포맷 표준화. |
| 빌드/배포 | `flutter build windows --release` + `flutter build macos --release` → zip | 코드사인 없이 실행 가능. Trade-off: macOS Gatekeeper 우회를 위한 "우클릭 열기" 안내 필요. |

**명시적 배제 리스트** (pubspec에 절대 추가 금지):
- `webview_flutter*`, `flutter_inappwebview`, `desktop_webview_window`
- `syncfusion_flutter_*` (상용), `gantt_chart` 유사 상용 패키지
- `path_provider`에서 `getApplicationSupportDirectory()` 경로 사용 금지 (실행파일 경로 기준으로만 동작)

---

## 섹션 2. 프로젝트 디렉토리 구조

```
jiragantt/
├── pubspec.yaml
├── analysis_options.yaml
├── ARCHITECTURE.md                  # 본 문서
├── lib/
│   ├── main.dart                    # runApp + AppConfig 부트스트랩
│   ├── app.dart                     # MaterialApp.router + 테마
│   ├── config/
│   │   ├── app_config.dart          # 실행파일 경로 해석 → data/config.json
│   │   └── portable_paths.dart      # Platform.resolvedExecutable 기반 path resolver
│   ├── data/
│   │   ├── jira_client.dart         # dio 래퍼, 저수준 REST
│   │   ├── jira_auth.dart           # PAT/Basic, flutter_secure_storage
│   │   ├── jira_repository.dart     # 추상 인터페이스 (도메인 ↔ 데이터)
│   │   ├── jira_repository_impl.dart
│   │   ├── local_db.dart            # drift 정의 (.g.dart 생성)
│   │   ├── dao/
│   │   │   ├── issues_dao.dart
│   │   │   ├── columns_dao.dart
│   │   │   └── sync_log_dao.dart
│   │   └── sync/
│   │       ├── excel_io.dart        # .xlsx ↔ WbsRow
│   │       ├── markdown_io.dart     # .md GFM 표 ↔ WbsRow
│   │       └── sync_planner.dart    # 3-way merge (base/local/remote)
│   ├── domain/
│   │   ├── wbs_row.dart
│   │   ├── wbs_tree.dart            # Epic → Story → Sub-task 트리 빌더
│   │   ├── column_schema.dart       # 사용자 정의 컬럼 정의
│   │   ├── sync_plan.dart           # add/update/delete/conflict enum
│   │   └── jira_field_mapping.dart  # 커스텀 필드 ID 매핑
│   ├── ui/
│   │   ├── setup/                   # Jira URL + PAT + 커스텀필드 ID 입력
│   │   ├── project_picker/
│   │   ├── wbs/                     # 트리 테이블 + 체크박스 + 컬럼 추가/삭제
│   │   ├── gantt/                   # CustomPaint 렌더러, 드래그 리사이즈
│   │   ├── detail/                  # 이슈 상세 편집(코멘트/설명/이력)
│   │   └── sync/                    # Import/Export 다이얼로그, Diff 프리뷰
│   └── util/
│       ├── result.dart              # Result<T,E>
│       └── retry.dart
├── windows/                         # flutter create 산출, 수정 최소화
├── macos/                           # 동일
├── test/                            # unit + widget
├── integration_test/                # 포터블 실행 확인용
├── scripts/
│   ├── pack_windows.ps1             # build → zip → dist/
│   └── pack_macos.sh
└── dist/                            # jiragantt-win-x64.zip, jiragantt-macos.zip
```

런타임 레이아웃 (실행파일 기준):
```
<exe_dir>/
├── jiragantt.exe            (Windows) 또는 jiragantt.app/ (macOS)
└── data/
    ├── config.json          # { baseUrl, username, customFields{...}, columnSchema[] }
    ├── cache.sqlite         # drift DB
    ├── logs/app.log
    └── exports/             # md/xlsx 내보내기 기본 위치
```

---

## 섹션 3. Jira API 매핑 (WBS 필드 ↔ Jira field id)

기본 경로: `{baseUrl}/rest/api/2/` (Jira Server/Data Center 8.x+).
Agile 경로: `{baseUrl}/rest/agile/1.0/`.
**인증**: `Authorization: Bearer <PAT>` (Jira DC 8.14+ PAT). 실패 시 Basic(username:password) 폴백. 사용자에게 설정 화면에서 선택 제공.

### 3.1 엔드포인트 카탈로그

| 용도 | 메서드 + 경로 | 비고 |
|------|-------------|------|
| 연결 검증 | `GET /rest/api/2/myself` | 200이면 OK, 401이면 PAT 재입력 |
| 프로젝트 목록 | `GET /rest/api/2/project` | 최초 1회 캐시 |
| 프로젝트 이슈 검색 | `GET /rest/api/2/search?jql=project={KEY}&fields={csv}&startAt={n}&maxResults=100` | 페이징 필수, 상한 100 |
| 이슈 단건 | `GET /rest/api/2/issue/{key}?fields=*all,-comment` | 상세 보기 |
| 이슈 업데이트 | `PUT /rest/api/2/issue/{key}` body=`{"fields":{...}}` | 부분 업데이트 지원 |
| 이슈 생성 | `POST /rest/api/2/issue` | Excel Import에서 신규 행 처리 |
| 이슈 삭제 | `DELETE /rest/api/2/issue/{key}` | TODO: verify — 조직별 권한 다름 |
| 필드 메타 | `GET /rest/api/2/field` | 커스텀 필드 ID 자동 추천용 |
| 이슈 상태 전이 | `GET /rest/api/2/issue/{key}/transitions` → `POST .../transitions` | 상태 변경 시 |
| Epic 이슈 목록 (Agile) | `GET /rest/agile/1.0/epic/{epicKey}/issue` | TODO: verify — Server/DC 버전별 지원 상이 |
| 의존성(issue links) | `issue.fields.issuelinks[]` + `POST /rest/api/2/issueLink` | 간트 화살표 표현 |

### 3.2 필드 매핑 테이블

| WBS 컬럼 | Jira 경로 | 타입 | 편집 | 비고 |
|---------|----------|------|------|------|
| key | `issue.key` | string | RO | 트리 식별자 |
| summary | `fields.summary` | string | RW | |
| issueType | `fields.issuetype.name` | enum | RW | Epic/Story/Task/Sub-task |
| status | `fields.status.name` | string | 전이 API로만 | 체크박스 완료 판별: status.statusCategory.key == "done" |
| priority | `fields.priority.name` | enum | RW | |
| assignee | `fields.assignee.name` (서버) / `accountId`(클라우드) | string | RW | **DC는 `name`, Cloud는 `accountId`** — 본 앱은 DC 전용이므로 `name` 사용 |
| reporter | `fields.reporter.name` | string | RO | |
| start | `fields.customfield_XXXXX` | date | RW | **ID는 설정 UI에서 주입** — default placeholder `customfield_10015` (TODO: verify, org-specific) |
| due | `fields.duedate` | date (YYYY-MM-DD) | RW | 표준 필드 |
| estimate | `fields.timeoriginalestimate` | seconds | RW | 초 단위 |
| progress | `fields.aggregateprogress.percent` | int(0-100) | RO | 계산 필드 |
| parentKey | `fields.parent.key` **또는** Epic Link 커스텀 | string | RW | Sub-task는 `parent`, Story→Epic은 Epic Link `customfield_YYYYY` (설정 주입, default `customfield_10008` TODO: verify) |
| labels | `fields.labels[]` | string[] | RW | |
| components | `fields.components[].name` | string[] | RW | |
| updated | `fields.updated` | ISO-8601 | RO | 충돌 해결 기준 |
| description | `fields.description` | ADF/wiki | RW | DC는 wiki-markup, ADF 아님 |
| checkbox(완료) | UI 파생 | bool | RW | status.statusCategory.key=="done" 로 양방향 매핑 (전이 API) |

### 3.3 커스텀 필드 ID 주입 계약 (Setup UI)

`data/config.json`:
```json
{
  "baseUrl": "https://jira.example.com",
  "authMode": "PAT",
  "username": "erik",
  "fieldMapping": {
    "startDate": "customfield_10015",
    "epicLink":  "customfield_10008",
    "sprint":    "customfield_10020",
    "storyPoints": "customfield_10016"
  },
  "customColumns": [
    { "displayName": "Start", "jiraFieldId": "customfield_10015", "order": 4, "width": 110 }
  ]
}
```
Setup 화면에서 `GET /rest/api/2/field` 호출 → 이름 검색 자동완성으로 ID 선택. 사용자가 수동 타이핑도 가능.

### 3.4 페이징/재시도 정책

- `startAt` 0부터 `maxResults=100` 반복, 응답 `total` 도달 시 종료.
- 429/5xx → 지수 백오프 1s,2s,4s (3회), 이후 사용자에게 노출.
- 401 → PAT 갱신 안내 다이얼로그. Refresh 없음(PAT 장기 토큰).
- 429 `Retry-After` 헤더 존중.

---

## 섹션 4. 데이터 모델 (Dart 스켈레톤 + SQLite DDL)

### 4.1 Dart 도메인 클래스

```dart
// lib/domain/wbs_row.dart
class WbsRow {
  final String key;                 // "PROJ-123"
  String summary;
  String issueType;                 // Epic | Story | Task | Sub-task
  String status;
  String statusCategory;            // new | indeterminate | done
  String? priority;
  DateTime? start;
  DateTime? due;
  int? originalEstimateSec;
  int progressPercent;              // 0..100
  String? assigneeName;
  String? assigneeDisplay;
  String? parentKey;                // Sub-task.parent or Story.epicLink
  List<String> labels;
  DateTime updatedRemote;           // 서버 updated (pull 시점)
  DateTime? updatedLocal;           // 로컬 편집 시각
  Map<String, dynamic> customFields;// columnSchema 기반 동적 값
  bool isDirty;                     // 업로드 대기
  bool isDone;                      // statusCategory=="done" 파생
}

// lib/domain/wbs_tree.dart
class WbsTree {
  final List<WbsNode> roots;        // Epic 또는 parent 없는 이슈
}
class WbsNode {
  final WbsRow row;
  final List<WbsNode> children;
  bool expanded;
  bool checked;                     // UI 체크박스 (status 전이와 양방향)
}

// lib/domain/column_schema.dart
class ColumnSchema {
  final int id;
  String displayName;
  String jiraFieldId;               // ex. customfield_10015 또는 "summary"
  int order;
  double width;
  bool visible;
  ColumnType type;                  // text|date|number|enum|user|labels
}

// lib/domain/sync_plan.dart
enum SyncAction { add, update, delete, conflict, noop }
class SyncPlanItem {
  final String? key;                // null이면 신규
  final SyncAction action;
  final Map<String, dynamic> before;
  final Map<String, dynamic> after;
  final List<String> conflictFields;
}
class SyncPlan { final List<SyncPlanItem> items; }
```

### 4.2 SQLite DDL (drift 정의)

```sql
-- 이슈 캐시
CREATE TABLE issues (
  key                 TEXT PRIMARY KEY,
  project_key         TEXT NOT NULL,
  summary             TEXT NOT NULL,
  issue_type          TEXT NOT NULL,
  status              TEXT NOT NULL,
  status_category     TEXT NOT NULL,           -- new/indeterminate/done
  priority            TEXT,
  start_date          TEXT,                    -- ISO-8601 date
  due_date            TEXT,
  original_estimate_s INTEGER,
  progress_percent    INTEGER NOT NULL DEFAULT 0,
  assignee_name       TEXT,
  assignee_display    TEXT,
  parent_key          TEXT,
  labels_json         TEXT NOT NULL DEFAULT '[]',
  updated_remote      TEXT NOT NULL,           -- Jira fields.updated
  updated_local       TEXT,                    -- 로컬 편집
  custom_fields_json  TEXT NOT NULL DEFAULT '{}',
  is_dirty            INTEGER NOT NULL DEFAULT 0,
  deleted_local       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_issues_parent ON issues(parent_key);
CREATE INDEX idx_issues_project ON issues(project_key);
CREATE INDEX idx_issues_dirty ON issues(is_dirty) WHERE is_dirty=1;

-- 컬럼 스키마 (사용자 추가/삭제)
CREATE TABLE columns_schema (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  display_name    TEXT NOT NULL,
  jira_field_id   TEXT NOT NULL,
  column_type     TEXT NOT NULL,               -- text|date|number|enum|user|labels
  order_index     INTEGER NOT NULL,
  width           REAL NOT NULL DEFAULT 120,
  visible         INTEGER NOT NULL DEFAULT 1
);

-- 동기화 로그
CREATE TABLE sync_log (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  ts        TEXT NOT NULL,                     -- ISO-8601
  direction TEXT NOT NULL,                     -- pull|push|export|import
  target    TEXT NOT NULL,                     -- jira|excel|markdown
  status    TEXT NOT NULL,                     -- ok|conflict|error
  detail    TEXT                                -- JSON blob
);

-- 3-way merge base 스냅샷 (pull 직후 저장, 충돌 검출용)
CREATE TABLE issue_base_snapshot (
  key            TEXT PRIMARY KEY,
  snapshot_json  TEXT NOT NULL,
  pulled_at      TEXT NOT NULL
);

-- 이슈 링크 (의존성)
CREATE TABLE issue_links (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  src_key     TEXT NOT NULL,
  dst_key     TEXT NOT NULL,
  link_type   TEXT NOT NULL,                   -- "blocks"|"is blocked by"|...
  UNIQUE(src_key, dst_key, link_type)
);
```

---

## 섹션 5. 동기화 프로토콜 (상태 머신 + 3-way Merge)

### 5.1 삼자 동기화 토폴로지

```
                 ┌──────────────┐
                 │ Jira Server  │
                 │  (source of  │
                 │   remote)    │
                 └──────┬───────┘
                  pull  │  push
                        ▼
  ┌───────────┐   ┌──────────────┐   ┌───────────────┐
  │ Excel/MD  │◀─▶│  Local DB    │◀─▶│  UI (WBS/간트)│
  │  (파일)   │ I/O│ cache.sqlite │edit│                │
  └───────────┘   └──────┬───────┘   └───────────────┘
                         │
                   is_dirty=1 대기
```

### 5.2 Sync 상태 머신 (ASCII)

```
 [IDLE]
   │  user: Connect
   ▼
 [AUTHENTICATING] ── fail ──▶ [AUTH_ERROR] ─ retry ─▶ [AUTHENTICATING]
   │  ok
   ▼
 [PULLING] ── network err ──▶ [PULL_ERROR] ─ retry ─▶ [PULLING]
   │  ok → snapshot 저장
   ▼
 [READY]  ◀────────────┐
   │  user edits       │
   ▼                   │
 [DIRTY]               │
   │  user: Push       │
   ▼                   │
 [PLANNING]            │
   │  SyncPlan 생성    │
   ▼                   │
 [PREVIEW] ── cancel ──┤
   │  confirm          │
   ▼                   │
 [PUSHING]             │
   │  ┌── conflict ───▶[CONFLICT_RESOLUTION]── user 선택 ──▶ [PUSHING]
   │  │                                                        │
   │  └── ok ──▶ [POST_PULL] ── ok ──▶ [READY] ─────────────────┘
   ▼
 [PUSH_ERROR] ─ retry ─▶ [PUSHING]

 Import(Excel/MD):   [READY] → [PARSING] → [PLANNING] → [PREVIEW] → [APPLYING_LOCAL] → [PUSHING] → [READY]
 Export(Excel/MD):   [READY] → [EXPORTING] → [READY]
```

### 5.3 3-way Merge 규칙

- **base** = `issue_base_snapshot` (마지막 pull 시점 원본)
- **local** = 현재 `issues` 행
- **remote** = push 직전 재조회한 Jira 값

필드별 판정:
1. `local == base` AND `remote != base` → remote 채택 (로컬 변경 없음)
2. `local != base` AND `remote == base` → local push (정상)
3. `local != base` AND `remote != base` AND `local == remote` → noop
4. `local != base` AND `remote != base` AND `local != remote` → **CONFLICT** (필드 단위로 사용자에게 선택 UI)

`updated` 필드는 판정 기준이 아닌 **트리거**로만 사용 (remote.updated > base.pulled_at 이면 remote 재조회 강제).

### 5.4 Excel/Markdown I/O 계약

**Excel 시트 구조** (`exports/wbs-{projectKey}-{ts}.xlsx`):
- 1번 시트 `WBS`: 헤더 1행 = `columns_schema.display_name` 순서대로.
- A열 `key` 고정(숨김 가능, 없으면 신규 행 = add).
- B열 `check` (TRUE/FALSE, status 완료 양방향).
- 날짜는 `YYYY-MM-DD` 문자열로 (Excel 날짜셀 이슈 회피).
- 2번 시트 `_meta`: `projectKey`, `pulledAt`, `fieldMappingHash` — import 시 베이스 검증.

**Markdown 표 구조** (`exports/wbs-{projectKey}-{ts}.md`):
```
<!-- jiragantt:meta projectKey=PROJ pulledAt=2026-04-17T12:00:00Z -->
| key | check | summary | type | start | due | assignee | progress |
|-----|-------|---------|------|-------|-----|----------|----------|
| PROJ-1 | [ ] | 설계 | Story | 2026-04-17 | 2026-04-20 | erik | 40 |
```
GFM 표만 지원. 중첩은 `parent` 열로 표현(옵션).

**Import 플로우**:
1. 파일 파싱 → 행별 `WbsRow` 후보
2. `key` 일치: local과 필드별 diff → `update`
3. `key` 없음: `add`
4. local에는 있으나 파일에 없음: 사용자 옵션 `keep|delete` 선택(기본 keep)
5. `_meta.fieldMappingHash`가 현재와 다르면 import 거부(설정 변경 경고)
6. `SyncPlan` 생성 → Preview → Apply (local + Jira 동시, 실패 시 롤백)

---

## 섹션 6. 화면 흐름

```
┌──────────┐   최초 실행 또는 config 없음
│  Splash  │──────────────┐
└────┬─────┘              ▼
     │               ┌─────────────────┐
     │               │  Setup Screen   │
     │               │  - baseUrl      │
     │               │  - auth(PAT/Basic)
     │               │  - 연결 테스트  │
     │               │  - 커스텀 필드  │
     │               │    ID 매핑      │
     │               └────────┬────────┘
     │  config 존재           │ 저장
     ▼                        ▼
┌───────────────────────────────────┐
│  Project Picker                   │
│  (GET /project 캐시)              │
└───────────────┬───────────────────┘
                ▼
┌─────────────────────────────────────────────────────┐
│  Main Workspace (탭 전환)                           │
│  ┌─────────┐  ┌────────┐  ┌────────┐  ┌─────────┐  │
│  │ WBS 트리│  │ 간트뷰 │  │ Sync   │  │ Settings│  │
│  │ 테이블  │  │        │  │ Panel  │  │         │  │
│  └────┬────┘  └───┬────┘  └───┬────┘  └─────────┘  │
│       │           │           │                    │
│       │  row 선택 │  bar 선택 │  Import/Export     │
│       ▼           ▼           ▼                    │
│   ┌──────────────────────────────────────┐         │
│   │  Issue Detail Drawer (우측 슬라이드) │         │
│   │  - 필드 편집  - 코멘트  - 이력       │         │
│   └──────────────────────────────────────┘         │
└─────────────────────────────────────────────────────┘
```

**WBS 탭**:
- 컬럼 헤더 우클릭 → `Add Column | Remove Column | Rename | Width Reset`
- 체크박스 열 고정, 체크 시 `POST /transitions` 호출(완료 카테고리로 전이)
- 행 드래그로 parent 재지정 (로컬 is_dirty=1, push 시 반영)

**간트 탭** (CustomPaint):
- 가로축 날짜(일/주/월 줌), 세로축 트리 행
- 바 드래그 → `start`/`due` 수정
- 바 경계 리사이즈 → 기간 변경
- 의존성 화살표는 `issue_links` 기반 (옵션 토글)

**상세 드로어**:
- 필드 편집(summary/description/assignee/priority/start/due/custom)
- 저장 = local DB + is_dirty=1. 즉시 push는 별도 버튼.

**Sync 패널**:
- Pull / Push / Export(xlsx|md) / Import(xlsx|md)
- Diff Preview 테이블 (색상: add=녹, update=노, delete=적, conflict=주황)

---

## 섹션 7. 포터블 배포 전략

### 7.1 Windows 11
1. 사전 요구: Flutter stable + Visual Studio 2022 "Desktop development with C++" 워크로드.
2. VSCode에서 `Ctrl+Shift+B` (태스크: **windows: portable build**) 또는
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1
   ```
3. 스크립트 동작:
   - `flutter pub get` → `dart run build_runner build --delete-conflicting-outputs` → `flutter build windows --release`
   - `build/windows/x64/runner/Release/` 전체를 `dist/jiragantt-windows-x64/`로 복사
   - 빈 `userdata/` 폴더 프리시드 (첫 실행 시 `config.json`, `cache.sqlite` 자동 생성). **`data/`는 Flutter asset 번들이므로 건드리지 않는다.**
   - `-Zip` 플래그 시 `dist/jiragantt-windows-x64.zip` 생성.
4. 사용자 실행: zip 풀고 `jiragantt.exe` 더블클릭.
5. **VC++ 재배포 의존성** — Flutter 3.x는 `msvcp140.dll` 등을 자체 번들하므로 별도 설치 불필요. 빌드 후 다른 머신에서 실행 테스트로 검증.

### 7.2 macOS
1. `flutter build macos --release`
2. 산출물: `build/macos/Build/Products/Release/jiragantt.app`
3. `scripts/pack_macos.sh`:
   - `jiragantt.app`을 `dist/` 로 복사
   - `xattr -cr jiragantt.app` (quarantine 제거 스크립트 동봉)
   - zip → `dist/jiragantt-macos.zip`
4. 사용자 실행: 우클릭 → 열기(서명 없음 경고 허용) 또는 `xattr -cr` 실행.
5. **macOS Entitlements**: `macos/Runner/*.entitlements`에서
   - `com.apple.security.network.client` = true (Jira 호출)
   - `com.apple.security.files.user-selected.read-write` = true (Excel/MD)
   - `com.apple.security.app-sandbox` = **false** (포터블 + 임의 경로 쓰기 필요)
   - Trade-off: Sandbox off는 App Store 배포 불가. 본 앱은 zip 배포 전제이므로 허용.

### 7.3 포터블 경로 해석 (핵심)

구현은 `lib/data/portable_paths.dart`. 디렉토리 이름은 **`userdata/`** (not `data/`).

```dart
Directory appDataDir() {
  final exe = File(Platform.resolvedExecutable);
  Directory base;
  if (Platform.isMacOS && exe.path.contains('.app/Contents/MacOS/')) {
    // exe: .../jiragantt.app/Contents/MacOS/jiragantt
    // base: .app 의 상위 디렉토리(포터블 zip 압축 해제 위치)
    base = exe.parent.parent.parent.parent;
  } else {
    base = exe.parent;                // Windows: jiragantt.exe 가 위치한 폴더
  }
  final d = Directory(p.join(base.path, 'userdata'));
  if (!d.existsSync()) d.createSync(recursive: true);
  return d;
}
```

**왜 `data/` 가 아니라 `userdata/` 인가?** Windows 빌드 산출물(`build/windows/x64/runner/Release/`)에는 Flutter 런타임이 `DartProject(L"data")`로 참조하는 asset 번들 `data/` 폴더가 이미 존재한다. 앱 상태를 같은 디렉토리에 저장하면 asset과 섞여 업데이트/배포 시 덮어쓰기 위험. macOS에서는 asset이 `.app/Contents/Frameworks/App.framework/Resources/flutter_assets/`에 있어 충돌은 없지만 **네이밍을 플랫폼 간에 통일**해 혼동을 줄인다.

**금지 사항**: `path_provider.getApplicationSupportDirectory()` 호출 금지. `Platform.environment['APPDATA']` 참조 금지. 모든 I/O는 `appDataDir()` 기준.

---

## 섹션 8. 배포 체크리스트

### Windows
- [ ] `jiragantt-win-x64.zip`을 다른 머신(VC++ 재배포 미설치)에서 풀어 실행 성공
- [ ] 폴더를 `C:\tools\jiragantt\`, `D:\apps\jiragantt\` 로 옮겨도 동일 동작
- [ ] USB 드라이브에서 실행 성공 (쓰기 권한 확인)
- [ ] `data/config.json`, `data/cache.sqlite` 가 exe 옆에 생성됨
- [ ] `%APPDATA%`, `%LOCALAPPDATA%` 에 파일 생성 **없음** (Process Monitor로 확인)
- [ ] 빌드 산출물에 `WebView2Loader.dll` 등 웹뷰 바이너리 **없음**
- [ ] `pubspec.lock` 에 `webview_*`, `syncfusion_*` 의존성 **없음**
- [ ] 방화벽 최초 차단 시 사용자 안내 표시
- [ ] Jira 연결 해제 후에도 local cache로 조회 가능

### macOS
- [ ] `jiragantt-macos.zip`을 푼 후 `xattr -cr jiragantt.app` 1회 실행으로 우클릭 열기 성공
- [ ] `/Applications`, `~/Desktop`, 외장 볼륨 어느 위치든 실행 성공
- [ ] `~/Library/Application Support/` 에 파일 생성 **없음** (`fs_usage` 로 확인)
- [ ] `.app/Contents/Frameworks/` 에 웹뷰/Chromium 프레임워크 **없음**
- [ ] Entitlements: `app-sandbox=false`, `network.client=true`
- [ ] Intel/Apple Silicon 각각 빌드 확인 (또는 universal binary)
- [ ] 한글 입력(한영 전환) 정상, 간트 드래그 시 trackpad 제스처 충돌 없음

### 공통
- [ ] 첫 실행 Setup → Project Picker → WBS 로드 E2E 스모크
- [ ] PAT 재입력 시나리오(401 발생) 정상
- [ ] Excel Import → Preview → Apply → Jira 반영 왕복 확인
- [ ] Markdown Import/Export 왕복 손실 없음(체크박스/날짜 포함)
- [ ] 충돌 시 필드별 선택 UI 동작
- [ ] 1000개 이슈 기준 간트 60fps 근접 (CustomPaint 렌더 프로파일)
- [ ] 로그 로테이션(`data/logs/app.log` 10MB×5 순환) 동작

---

## TODO: verify 항목 (불확실 엔드포인트/스펙)

- `DELETE /rest/api/2/issue/{key}` — 조직 권한 정책에 따라 403 빈번. builder에서 실측.
- Agile v1.0 `/epic/{epicKey}/issue` — DC 8.x 버전별 지원 편차. 대체: JQL `"Epic Link" = PROJ-1`.
- Epic Link 필드 ID default `customfield_10008` — 조직마다 상이, Setup에서 필수 입력으로 변경 고려.
- Start Date 필드 default `customfield_10015` — Jira Software 표준이나 보장 없음.
- Description 포맷 — DC는 wiki-markup. 일부 DC에 ADF 플러그인 있을 수 있음 → sync-specialist가 `fields.renderedFields` 로 검증.
- 403/429 재시도 정책 세부 — sync-specialist가 실서버에서 헤더 확인.
