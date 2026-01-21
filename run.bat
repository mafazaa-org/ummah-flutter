@echo off
echo ====================================
echo   Social Media App - Flutter
echo ====================================
echo.

REM إعادة تحميل PATH
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo Checking Flutter installation...
call flutter --version >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: Flutter is not installed or not in PATH
    echo.
    echo Please run: .\FIND_FLUTTER.bat
    echo.
    pause
    exit /b 1
)

echo [OK] Flutter is ready!
echo.

echo Installing/Updating dependencies...
call flutter pub get
if errorlevel 1 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo ====================================
echo   Starting the app...
echo ====================================
echo.
echo Make sure the backend is running on http://localhost:3000
echo.
echo Press Ctrl+C to stop the app
echo.
echo ====================================
echo.

call flutter run

pause
