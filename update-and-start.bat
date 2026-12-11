@echo off
cd /d "%~dp0"
py -3 scripts\update_and_start.py
if errorlevel 1 echo Update or startup failed. See messages above.
pause
