@echo off
echo ====================================
echo   Test Flutter Installation
echo ====================================
echo.

echo Reloading PATH in current session...
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo.
echo Testing Flutter...
flutter --version
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Flutter still not found
    echo.
    echo Please do ONE of the following:
    echo 1. Close this window and open a NEW PowerShell window
    echo 2. Or restart your computer
    echo.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Flutter is working!
echo.
echo You can now run:
echo   flutter pub get
echo   .\run.bat
echo.
pause
