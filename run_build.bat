@echo off
cd /d "c:\project\deneme1_yedek\v5\mobile_app"
set FLUTTER_ROOT=C:\Users\TCEMIYILDIZ\flutter
set CHROME_EXECUTABLE=C:\Program Files\Google\Chrome\Application\chrome.exe
set FLUTTER_SUPPRESS_ANALYTICS=true
set CI=true
set PUB_ENVIRONMENT=flutter_bot

set DART=C:\Users\TCEMIYILDIZ\flutter\bin\cache\dart-sdk\bin\dart.exe
set PACKAGES=C:\Users\TCEMIYILDIZ\flutter\packages\flutter_tools\.dart_tool\package_config.json
set SCRIPT=C:\Users\TCEMIYILDIZ\flutter\packages\flutter_tools\bin\flutter_tools.dart

echo === START: %date% %time% === > flutter_build_log.txt
echo Running: dart flutter_tools.dart build web >> flutter_build_log.txt
"%DART%" --packages="%PACKAGES%" "%SCRIPT%" build web --release --suppress-analytics --no-version-check >> flutter_build_log.txt 2>&1
echo === END: errorlevel=%ERRORLEVEL% %date% %time% === >> flutter_build_log.txt
echo DONE
