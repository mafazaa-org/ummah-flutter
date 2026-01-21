@echo off
echo ====================================
echo   Run on Windows Desktop
echo ====================================
echo.

REM إعادة تحميل PATH
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo Starting app on Windows...
call flutter run -d windows

pause
