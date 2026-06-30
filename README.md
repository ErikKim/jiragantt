# jiragantt

Flutter Desktop (Windows + macOS) app for connecting to an installed Jira
Server / Data Center, showing the backlog as a WBS table + Gantt chart, and
round-tripping it through xlsx / Markdown files.

Distributed as a **portable zip**: extract anywhere, double-click the
executable, and all state lives in a `userdata/` folder beside it. No
installer, no registry keys, no `%AppData%` usage.

---

## Build on Windows (VSCode)

Prerequisites on the Windows box:

1. [Flutter stable](https://docs.flutter.dev/get-started/install/windows)
   (3.41+). Confirm with `flutter doctor -v`.
2. Visual Studio 2022 with the **"Desktop development with C++"** workload
   (required by `flutter build windows`).
3. VSCode with the **Flutter** extension (already recommended via
   `.vscode/extensions.json`).

Clone + open the folder, then run one of:

### A. One-shot portable build

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1
```

or just double-click `scripts\build_windows.bat`. Outputs:

```
dist/jiragantt-windows-x64/
  jiragantt.exe
  flutter_windows.dll
  data/                 # Flutter asset bundle (do NOT rename)
  *.dll                 # plugin DLLs
  userdata/             # created on first run
  README.txt
```

Add `-Zip` to also create `dist/jiragantt-windows-x64.zip`.

### B. VSCode tasks

Run `Ctrl+Shift+P` → **Tasks: Run Task**:

- `flutter: pub get`
- `drift: build_runner (one-shot)` — regenerate `lib/data/local_db.g.dart`
- `windows: portable build` (default build task, `Ctrl+Shift+B`)
- `windows: portable build (zip)`
- `windows: run portable exe` — builds then launches the staged `.exe`

### C. VSCode debug launch

`Run and Debug` panel → **jiragantt (Windows desktop, debug)** uses the Dart
extension's launcher (`lib/main.dart`, `deviceId: windows`). Hot-reload
works. Release/profile launch configs are available too.

---

## Build on macOS

Same project, same code. Prerequisites: Xcode, CocoaPods
(`brew install cocoapods`). Then:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter build macos --release
```

Output: `build/macos/Build/Products/Release/jiragantt.app` — the `.app`
bundle is itself portable; `userdata/` is created as a sibling of the
`.app` on first run.

---

## Project layout

```
lib/
  main.dart, app.dart        # Riverpod + go_router root
  config/                    # AppConfig + secure-storage PAT
  data/
    jira_client.dart         # Dio-based Jira Server REST client
    jira_repository.dart     # abstract contract + Mock
    jira_repository_impl.dart# real impl used in release
    local_db.dart            # drift schema + DAOs
    portable_paths.dart      # exe-relative userdata/ resolver
    sync/                    # excel_io, markdown_io, sync_planner
  domain/                    # WbsRow, WbsTree, JiraFieldMapping, SyncPlan
  ui/                        # setup, project_picker, wbs, gantt, detail, sync
windows/  macos/             # platform runner scaffolds
scripts/                     # build_windows.ps1 / build_windows.bat
.vscode/                     # tasks, launch, settings, extensions
```

See `ARCHITECTURE.md` for the authoritative module contracts and
`SYNC_PROTOCOL.md` for the 3-way merge rules.

---

## Portable state

Everything mutable lives in `userdata/` (sibling of the exe / .app):

```
userdata/
  config.json      # base URL, project key, field mapping
  cache.sqlite     # issues, base snapshots, sync log
  exports/         # xlsx / md exports
  logs/
```

Exception: the Jira PAT is written to the **OS secure store** (Windows
Credential Manager / macOS Keychain) via `flutter_secure_storage`. Copying
`userdata/` to another machine migrates your WBS cache and settings, but
not the PAT — re-enter it in the Setup screen on the new machine.

To reset all state, close the app and delete `userdata/`.
