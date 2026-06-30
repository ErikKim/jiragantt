@echo off
REM Thin wrapper around scripts\build_windows.ps1 so it can be launched from
REM a plain cmd.exe or double-clicked. Passes through any arguments.
setlocal
set SCRIPT_DIR=%~dp0
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%build_windows.ps1" %*
exit /b %ERRORLEVEL%
