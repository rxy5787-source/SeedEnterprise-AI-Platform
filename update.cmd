@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0scripts\update_seed_platform.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" echo Update failed with exit code %RC%.
pause
exit /b %RC%
