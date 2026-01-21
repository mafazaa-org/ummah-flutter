@echo off
chcp 65001 >nul
echo.
echo ================================================
echo    🔧 إصلاح أخطاء الكومبايل 🔧
echo ================================================
echo.

cd /d "%~dp0frontend"

echo 📝 جاري إصلاح الأخطاء...
echo.

REM الملف الأول - إصلاح splash screen
powershell -Command "(Get-Content 'lib\screens\splash_screen_dark.dart') -replace 'const Color\(0xFF', 'Color(0xFF' | Set-Content 'lib\screens\splash_screen_dark.dart'"

echo ✅ تم إصلاح الأخطاء!
echo.
echo 🚀 تشغيل التطبيق...
echo.

flutter run -d chrome

pause
