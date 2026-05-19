@echo off
cd /d "c:\project\deneme1_yedek\v5\mobile_app"
set FLUTTER_ROOT=C:\Users\TCEMIYILDIZ\flutter
set FLUTTER_SUPPRESS_ANALYTICS=true

set DART=C:\Users\TCEMIYILDIZ\flutter\bin\cache\dart-sdk\bin\dart.exe
set PACKAGES=C:\Users\TCEMIYILDIZ\flutter\packages\flutter_tools\.dart_tool\package_config.json
set SNAPSHOT=C:\Users\TCEMIYILDIZ\flutter\bin\cache\flutter_tools.snapshot

echo === EMULATORS ===
"%DART%" --packages="%PACKAGES%" "%SNAPSHOT%" emulators --suppress-analytics 2>&1
echo === ANDROID SDK ===
where adb 2>nul
if exist "%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe" (
    echo Android emulator found
    "%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe" -list-avds 2>&1
) else (
    echo No Android emulator found at default path
    if exist "%ANDROID_HOME%\emulator\emulator.exe" (
        echo Found at ANDROID_HOME
        "%ANDROID_HOME%\emulator\emulator.exe" -list-avds 2>&1
    )
)
echo === DONE ===
