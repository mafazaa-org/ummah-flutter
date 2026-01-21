@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ==========================================
echo   Installing Flutter Dependencies
echo ==========================================
echo.

flutter pub get

echo.
echo ==========================================
echo   Installation Complete!
echo ==========================================
pause
