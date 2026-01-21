@echo off
echo ====================================
echo   Quick Start - Flutter App
echo ====================================
echo.

echo Step 1: Reloading PATH...
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo.
echo Step 2: Testing Flutter...
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Flutter not found
    echo.
    echo Please close this window and open a NEW PowerShell window
    echo Then run this script again
    echo.
    pause
    exit /b 1
)

echo [OK] Flutter is working!
echo.

echo Step 3: Installing dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo Step 4: Starting the app...
echo.
flutter run

pause
