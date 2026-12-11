@echo off
cd /d "%~dp0" || exit /b 1
if exist "runtime\windows-local.cmd" call "runtime\windows-local.cmd"
if not defined SEED_PYTHON_BIN if exist "%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe" set "SEED_PYTHON_BIN=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if defined SEED_PYTHON_BIN (
  "%SEED_PYTHON_BIN%" -B scripts\update_hr_demo.py
) else (
  py -3 -B scripts\update_hr_demo.py
)
if errorlevel 1 (
  pause
  exit /b 1
)
call "%~dp0start-hr-demo.bat"
