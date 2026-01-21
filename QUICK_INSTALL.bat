@echo off
echo ====================================
echo   Flutter Quick Install Helper
echo ====================================
echo.

echo This script will help you install Flutter on Windows
echo.

set /p INSTALL_PATH="Enter Flutter installation path (default: C:\src\flutter): "
if "%INSTALL_PATH%"=="" set INSTALL_PATH=C:\src\flutter

echo.
echo Installation path: %INSTALL_PATH%
echo.

set /p CONTINUE="Do you want to continue? (Y/N): "
if /i not "%CONTINUE%"=="Y" (
    echo Installation cancelled.
    pause
    exit /b 0
)

echo.
echo Step 1: Creating directory...
if not exist "%INSTALL_PATH%" mkdir "%INSTALL_PATH%"

echo.
echo Step 2: Downloading Flutter...
echo Please download Flutter manually from:
echo https://docs.flutter.dev/get-started/install/windows
echo.
echo After downloading, extract the ZIP file to: %INSTALL_PATH%
echo.

set /p EXTRACTED="Have you extracted Flutter to %INSTALL_PATH%? (Y/N): "
if /i not "%EXTRACTED%"=="Y" (
    echo Please extract Flutter first, then run this script again.
    pause
    exit /b 1
)

echo.
echo Step 3: Adding Flutter to PATH...
setx PATH "%PATH%;%INSTALL_PATH%\bin"
if %errorlevel% neq 0 (
    echo WARNING: Failed to add Flutter to PATH automatically.
    echo Please add %INSTALL_PATH%\bin to PATH manually.
    echo.
    echo To add manually:
    echo 1. Search for "Environment Variables" in Windows
    echo 2. Click "Edit the system environment variables"
    echo 3. Click "Environment Variables"
    echo 4. Select "Path" in User variables and click "Edit"
    echo 5. Click "New" and add: %INSTALL_PATH%\bin
    echo 6. Click "OK" in all windows
    echo 7. Close and reopen PowerShell
    pause
    exit /b 1
)

echo.
echo Flutter has been added to PATH!
echo.
echo IMPORTANT: Close this window and open a NEW PowerShell window.
echo Then run: flutter --version
echo.
pause
