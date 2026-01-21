@echo off
echo ====================================
echo   Run on Web (Chrome)
echo ====================================
echo.

REM إعادة تحميل PATH
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo Starting app on Chrome...
echo Note: HTML renderer is configured in index.html
echo.
echo Cleaning build cache...
call flutter clean
echo.
echo Getting dependencies...
call flutter pub get
echo.
echo Starting app...
call flutter run -d chrome

pause
