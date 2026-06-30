<#
.SYNOPSIS
    Builds jiragantt as a portable Windows x64 application and stages it
    under dist/jiragantt-windows-x64/.

.DESCRIPTION
    Run this script from the repository root on a Windows machine with
    Flutter stable + Visual Studio 2022 "Desktop development with C++"
    workload installed.

        powershell -ExecutionPolicy Bypass -File scripts/build_windows.ps1

    Produces:
      dist/jiragantt-windows-x64/
        jiragantt.exe
        flutter_windows.dll
        data/                # Flutter asset bundle (do not rename)
        <plugin>.dll ...
        userdata/            # created on first run; portable app data
        README.txt

    Optionally zips the staged directory into dist/jiragantt-windows-x64.zip.
#>

[CmdletBinding()]
param(
    [switch]$SkipPubGet,
    [switch]$SkipCodegen,
    [switch]$Zip,
    [string]$StageDir = "dist/jiragantt-windows-x64"
)

$ErrorActionPreference = "Stop"

function Step($msg) {
    Write-Host "==> $msg" -ForegroundColor Cyan
}

function Require-Cmd($name) {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
        throw "Required command not found on PATH: $name"
    }
}

# --- Preflight -----------------------------------------------------------
Require-Cmd flutter
Require-Cmd dart

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

Step "Using repository: $repoRoot"
flutter --version | Select-Object -First 3

# --- pub get -------------------------------------------------------------
if (-not $SkipPubGet) {
    Step "flutter pub get"
    flutter pub get
}

# --- drift codegen -------------------------------------------------------
if (-not $SkipCodegen) {
    Step "dart run build_runner build --delete-conflicting-outputs"
    dart run build_runner build --delete-conflicting-outputs
}

# --- release build -------------------------------------------------------
Step "flutter build windows --release"
flutter build windows --release

$releaseDir = Join-Path $repoRoot "build/windows/x64/runner/Release"
if (-not (Test-Path $releaseDir)) {
    throw "Release directory not found: $releaseDir"
}

# --- stage portable bundle -----------------------------------------------
$stagePath = Join-Path $repoRoot $StageDir
if (Test-Path $stagePath) {
    Step "Cleaning previous stage: $stagePath"
    Remove-Item -Recurse -Force $stagePath
}
New-Item -ItemType Directory -Path $stagePath | Out-Null

Step "Copying release artefacts to $stagePath"
Copy-Item -Recurse -Force -Path (Join-Path $releaseDir "*") -Destination $stagePath

# Seed an empty userdata/ so the first launch finds a writable dir even on
# read-only extracts (the app will repopulate it).
New-Item -ItemType Directory -Path (Join-Path $stagePath "userdata") -Force | Out-Null

$readme = @"
jiragantt — Portable Windows build
===================================

Contents:
  jiragantt.exe         launcher
  flutter_windows.dll   Flutter engine
  data/                 Flutter asset bundle (DO NOT DELETE OR RENAME)
  *.dll                 plugin runtime libraries
  userdata/             created on first run; stores config.json,
                        cache.sqlite, exports/, logs/

First run:
  1. Extract this folder anywhere (e.g. D:\Tools\jiragantt\).
  2. Double-click jiragantt.exe.
  3. Setup screen will open; enter your Jira base URL and PAT.

Notes:
  * The PAT is stored in Windows Credential Manager (via
    flutter_secure_storage). Copying userdata/ to another machine
    migrates your WBS cache and settings, but NOT the PAT — you will
    need to re-enter it.
  * To reset all state, delete userdata/ while the app is closed.
"@

$readme | Out-File -FilePath (Join-Path $stagePath "README.txt") -Encoding utf8

Step "Stage contents:"
Get-ChildItem $stagePath | Format-Table Name,Length -AutoSize

if ($Zip) {
    $zipPath = "$stagePath.zip"
    if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
    Step "Compressing to $zipPath"
    Compress-Archive -Path (Join-Path $stagePath "*") -DestinationPath $zipPath
    Write-Host "Archive: $zipPath" -ForegroundColor Green
}

Write-Host ""
Write-Host "BUILD OK — portable bundle ready at $stagePath" -ForegroundColor Green
