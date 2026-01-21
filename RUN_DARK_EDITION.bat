@echo off
chcp 65001 >nul
echo.
echo ================================================
echo    🌙 Social Connect - Dark Edition 🌙
echo ================================================
echo.
echo 📱 بدء تشغيل التطبيق...
echo.

cd /d "%~dp0"

echo 📦 تحديث الحزم...
call flutter pub get

echo.
echo 🚀 تشغيل التطبيق في Chrome...
echo.

call flutter run -d chrome

echo.
echo ✅ تم!
pause
