@echo off
echo === CHECKING INSTALLED SYSTEM IMAGES ===
"%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat" --list_installed 2>&1 | findstr /i "system-images"
echo.
echo === CHECKING AVD MANAGER ===
if exist "%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\avdmanager.bat" (
    echo avdmanager found
    "%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\avdmanager.bat" list avd 2>&1
) else (
    echo avdmanager not found at cmdline-tools\latest
    dir /s /b "%LOCALAPPDATA%\Android\Sdk\cmdline-tools\*avdmanager*" 2>nul
    dir /s /b "%LOCALAPPDATA%\Android\Sdk\tools\*avdmanager*" 2>nul
)
echo === AVAILABLE EMULATOR IMAGES ===
"%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe" -list-avds 2>&1
echo === DONE ===
