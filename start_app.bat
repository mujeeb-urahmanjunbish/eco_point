@echo off
set ADB="C:\Users\Omaid Computer\AppData\Local\Android\Sdk\platform-tools\adb.exe"

echo Configuring device connection...
%ADB% reverse tcp:5000 tcp:5000

echo Starting Backend Server...
start "EcoPoints Backend" cmd /c "cd backend && npm start"

echo Building APK...
call flutter build apk --debug

echo.
echo Pushing APK to device (avoiding streamed install)...
%ADB% push build\app\outputs\flutter-apk\app-debug.apk /data/local/tmp/app-debug.apk
if %ERRORLEVEL% NEQ 0 goto :error

echo.
echo Installing APK from device storage...
%ADB% shell pm install -t -r /data/local/tmp/app-debug.apk
if %ERRORLEVEL% NEQ 0 goto :error

echo.
echo Installation Successful. Starting App...
%ADB% shell am start -n com.example.eco_point.dev/com.example.eco_point.MainActivity
exit /b

:error
echo.
echo ================================================================
echo INSTALLATION FAILED!
echo Please read the error message above carefully.
echo.
echo Common Fixes:
echo 1. Check "Auto Blocker" in Phone Settings > Security > Auto Blocker (Turn OFF).
echo 2. Check if storage is full.
echo 3. Uninstall any existing "EcoPoints" app manually.
echo ================================================================
pause
exit /b
