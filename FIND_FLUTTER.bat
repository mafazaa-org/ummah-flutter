@echo off
echo ====================================
echo   Find Flutter on Desktop
echo ====================================
echo.

echo Searching for Flutter on Desktop...
echo.

set DESKTOP_PATH=%USERPROFILE%\Desktop

echo Desktop path: %DESKTOP_PATH%
echo.

if exist "%DESKTOP_PATH%\flutter\bin\flutter.bat" (
    echo [FOUND] Flutter at: %DESKTOP_PATH%\flutter
    echo.
    set FLUTTER_PATH=%DESKTOP_PATH%\flutter
    goto :add_to_path
)

if exist "%DESKTOP_PATH%\flutter_windows\bin\flutter.bat" (
    echo [FOUND] Flutter at: %DESKTOP_PATH%\flutter_windows
    echo.
    set FLUTTER_PATH=%DESKTOP_PATH%\flutter_windows
    goto :add_to_path
)

echo Searching in Desktop subdirectories...
echo.

for /d %%d in ("%DESKTOP_PATH%\*") do (
    if exist "%%d\bin\flutter.bat" (
        echo [FOUND] Flutter at: %%d
        echo.
        set FLUTTER_PATH=%%d
        goto :add_to_path
    )
)

echo [NOT FOUND] Flutter not found on Desktop
echo.
echo Please check:
echo 1. Is Flutter extracted on Desktop?
echo 2. What is the exact folder name?
echo.
set /p FLUTTER_PATH="Enter the full path to Flutter folder: "

if not exist "%FLUTTER_PATH%\bin\flutter.bat" (
    echo Error: Flutter not found at %FLUTTER_PATH%
    echo Please check the path and try again.
    pause
    exit /b 1
)

:add_to_path
echo.
echo Adding Flutter to PATH...
echo Path: %FLUTTER_PATH%\bin
echo.

setx PATH "%PATH%;%FLUTTER_PATH%\bin"
if %errorlevel% neq 0 (
    echo.
    echo WARNING: Failed to add Flutter to PATH automatically.
    echo.
    echo Please add manually:
    echo 1. Search for "Environment Variables" in Windows
    echo 2. Click "Edit the system environment variables"
    echo 3. Click "Environment Variables"
    echo 4. Select "Path" in User variables and click "Edit"
    echo 5. Click "New" and add: %FLUTTER_PATH%\bin
    echo 6. Click "OK" in all windows
    echo 7. Close and reopen PowerShell
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Flutter has been added to PATH!
echo.
echo IMPORTANT: Close this window and open a NEW PowerShell window.
echo Then run: flutter --version
echo.
pause
