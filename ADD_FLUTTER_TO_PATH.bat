@echo off
echo ====================================
echo   Add Flutter to PATH
echo ====================================
echo.

echo This script will add Flutter to your PATH
echo.

set /p FLUTTER_PATH="Enter Flutter path (example: C:\Users\DANTECH\Desktop\flutter): "
if "%FLUTTER_PATH%"=="" (
    echo Error: Path cannot be empty
    pause
    exit /b 1
)

if not exist "%FLUTTER_PATH%\bin\flutter.bat" (
    echo Error: Flutter not found at %FLUTTER_PATH%
    echo Please check the path and try again.
    pause
    exit /b 1
)

echo.
echo Flutter found at: %FLUTTER_PATH%
echo.

set FLUTTER_BIN=%FLUTTER_PATH%\bin

echo Adding Flutter to PATH...
setx PATH "%PATH%;%FLUTTER_BIN%"
if %errorlevel% neq 0 (
    echo.
    echo WARNING: Failed to add Flutter to PATH automatically.
    echo.
    echo Please add manually:
    echo 1. Search for "Environment Variables" in Windows
    echo 2. Click "Edit the system environment variables"
    echo 3. Click "Environment Variables"
    echo 4. Select "Path" in User variables and click "Edit"
    echo 5. Click "New" and add: %FLUTTER_BIN%
    echo 6. Click "OK" in all windows
    echo 7. Close and reopen PowerShell
    pause
    exit /b 1
)

echo.
echo [OK] Flutter has been added to PATH!
echo.
echo IMPORTANT: Close this window and open a NEW PowerShell window.
echo Then run: flutter --version
echo.
pause
