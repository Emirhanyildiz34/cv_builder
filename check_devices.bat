@echo off
cd /d "c:\project\deneme1_yedek\v5\mobile_app"
set FLUTTER_ROOT=C:\Users\TCEMIYILDIZ\flutter
set CHROME_EXECUTABLE=C:\Program Files\Google\Chrome\Application\chrome.exe
set FLUTTER_SUPPRESS_ANALYTICS=true

set DART=C:\Users\TCEMIYILDIZ\flutter\bin\cache\dart-sdk\bin\dart.exe
set PACKAGES=C:\Users\TCEMIYILDIZ\flutter\packages\flutter_tools\.dart_tool\package_config.json
set SNAPSHOT=C:\Users\TCEMIYILDIZ\flutter\bin\cache\flutter_tools.snapshot

echo === FLUTTER DEVICES ===
"%DART%" --packages="%PACKAGES%" "%SNAPSHOT%" devices --suppress-analytics 2>&1
echo === FLUTTER DOCTOR ===
"%DART%" --packages="%PACKAGES%" "%SNAPSHOT%" doctor --suppress-analytics 2>&1
echo === DONE ===
