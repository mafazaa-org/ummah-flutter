@echo off
echo ====================================
echo   Enable Windows & Web Support
echo ====================================
echo.

REM إعادة تحميل PATH
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo Enabling Windows desktop support...
call flutter create --platforms=windows,web,android,ios .

if errorlevel 1 (
    echo ERROR: Failed to enable platforms
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Platforms enabled!
echo.
echo You can now run:
echo   flutter run -d windows
echo   flutter run -d chrome
echo   flutter run -d edge
echo.
pause
