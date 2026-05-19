@echo off
cd /d "c:\project\deneme1_yedek\v5\mobile_app"
set FLUTTER_ROOT=C:\Users\TCEMIYILDIZ\flutter
set CHROME_EXECUTABLE=C:\Program Files\Google\Chrome\Application\chrome.exe
set FLUTTER_SUPPRESS_ANALYTICS=true
set CI=true

set DART=C:\Users\TCEMIYILDIZ\flutter\bin\cache\dart-sdk\bin\dart.exe
set PACKAGES=C:\Users\TCEMIYILDIZ\flutter\packages\flutter_tools\.dart_tool\package_config.json
set SNAPSHOT=C:\Users\TCEMIYILDIZ\flutter\bin\cache\flutter_tools.snapshot

echo === BUILD START: %date% %time% ===
echo Building Flutter web app...
"%DART%" --packages="%PACKAGES%" "%SNAPSHOT%" build web --release --suppress-analytics --no-version-check
echo === BUILD END: errorlevel=%ERRORLEVEL% %date% %time% ===
if exist "build\web\index.html" (
    echo SUCCESS - serving on port 8083
    cd build\web
    python -m http.server 8083
) else (
    echo FAILED - no build output
    pause
)
