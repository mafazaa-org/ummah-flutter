@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ==========================================
echo   Quick Run - Social Connect
echo ==========================================
echo.
echo Cleaning build cache...
flutter clean
echo.
echo Getting dependencies...
flutter pub get
echo.
echo Running on Chrome (Web)...
echo.
flutter run -d chrome
