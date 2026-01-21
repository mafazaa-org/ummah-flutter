@echo off
echo ====================================
echo   Flutter Installation Checker
echo ====================================
echo.

echo Checking Flutter installation...
echo.

where flutter >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] Flutter is NOT installed or not in PATH
    echo.
    echo Please install Flutter first:
    echo 1. Download from: https://docs.flutter.dev/get-started/install/windows
    echo 2. Extract to C:\src\flutter (or any path without spaces)
    echo 3. Add Flutter\bin to PATH
    echo 4. Close and reopen PowerShell
    echo.
    echo Or run: QUICK_INSTALL.bat
    pause
    exit /b 1
)

echo [OK] Flutter is installed!
echo.

echo Flutter version:
flutter --version
echo.

echo Running Flutter Doctor...
echo.
flutter doctor
echo.

echo ====================================
echo   Installation Check Complete
echo ====================================
echo.

pause
