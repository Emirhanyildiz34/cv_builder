@echo off
cd /d "c:\project\deneme1_yedek\v5\mobile_app"
set FLUTTER_ROOT=C:\Users\TCEMIYILDIZ\flutter
set FLUTTER_SUPPRESS_ANALYTICS=true
set ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk
set ANDROID_SDK_ROOT=%LOCALAPPDATA%\Android\Sdk

set DART=C:\Users\TCEMIYILDIZ\flutter\bin\cache\dart-sdk\bin\dart.exe
set PACKAGES=C:\Users\TCEMIYILDIZ\flutter\packages\flutter_tools\.dart_tool\package_config.json
set SNAPSHOT=C:\Users\TCEMIYILDIZ\flutter\bin\cache\flutter_tools.snapshot

echo === Launching emulator ===
"%DART%" --packages="%PACKAGES%" "%SNAPSHOT%" emulators --launch flutter_mobile --suppress-analytics 2>&1
echo === Launch ERRORLEVEL: %ERRORLEVEL% ===
echo === Waiting for device to boot ===
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" wait-for-device
echo === Device connected ===
echo === Running Flutter app ===
"%DART%" --packages="%PACKAGES%" "%SNAPSHOT%" run --suppress-analytics --no-version-check 2>&1
echo === Run ERRORLEVEL: %ERRORLEVEL% ===
