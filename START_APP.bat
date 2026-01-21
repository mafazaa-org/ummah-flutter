@echo off
echo ====================================
echo   Start Social Media App
echo ====================================
echo.

echo Step 1: Reloading PATH...
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

echo.
echo Step 2: Checking Flutter...
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Flutter not found
    echo Please reload PATH first
    pause
    exit /b 1
)

echo [OK] Flutter is ready!
echo.

echo Step 3: Checking backend connection...
echo.
echo IMPORTANT: Make sure the backend is running!
echo Backend should be at: http://localhost:3000
echo.
echo To start backend:
echo   1. Open a NEW terminal
echo   2. cd ..\backend
echo   3. npm run start:dev
echo.
pause

echo.
echo Step 4: Starting Flutter app...
echo.
flutter run

pause
