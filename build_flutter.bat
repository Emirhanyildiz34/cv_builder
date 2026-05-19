@echo off
cd /d "c:\project\deneme1_yedek\v5\mobile_app"
set FLUTTER_ROOT=C:\Users\TCEMIYILDIZ\flutter
set PATH=%FLUTTER_ROOT%\bin;%PATH%
echo === FLUTTER BUILD START ===
call flutter build web --release --verbose 2>&1
echo === FLUTTER BUILD END (errorlevel=%ERRORLEVEL%) ===
if exist "build\web\index.html" (
    echo BUILD SUCCESS - index.html exists
) else (
    echo BUILD FAILED - no index.html
)
