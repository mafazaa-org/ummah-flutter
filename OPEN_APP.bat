@echo off
REM ملف بسيط لفتح التطبيق

REM إعادة تحميل PATH
call powershell -Command "$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')"

REM تشغيل Flutter مباشرة
call flutter run
