@echo off
setlocal
set SRC=D:\V90S
set BOOT=
set USERDATA=

for %%D in (E F G H I J K L M N) do (
    if exist "%%D:\bootlogo.bmp" if exist "%%D:\boot-custom.sh" set BOOT=%%D
    if exist "%%D:\system\slot-bootgame.sh" set USERDATA=%%D
)

if not defined BOOT (
    echo [ERR] Cannot find KNULLI boot partition.
    pause
    exit /b 1
)

echo [INFO] boot partition     = %BOOT%:
echo [INFO] userdata partition = %USERDATA%:
echo.

rem IMPORTANT: keep KNULLI's stock a133 audio stack untouched.
rem Setting ALSA "digital volume" to anything other than 0 mutes this codec.
rem Volume is controlled solely by knulli.conf audio.volume (pactl) and
rem audio.headphone=7 (which is the built-in speaker gain on V90S).
copy /Y "%SRC%\logo-output\bootlogo.bmp" "%BOOT%:\bootlogo.bmp"
copy /Y "%SRC%\slot-share\boot-custom-official.sh" "%BOOT%:\boot-custom.sh"
if defined USERDATA (
    copy /Y "%SRC%\logo-output\bootlogo.bmp" "%USERDATA%:\slot\Config\bootlogo.bmp"
    copy /Y "%SRC%\slot-share\slot-bootgame-bar.sh" "%USERDATA%:\system\slot-bootgame.sh"
    copy /Y "%SRC%\slot-share\boot-splash-bar" "%USERDATA%:\slot\System\boot-splash"
    copy /Y "%SRC%\slot-share\slot-health.sh" "%USERDATA%:\system\slot-health.sh"
    copy /Y "%SRC%\slot-share\slot-watchdog.sh" "%USERDATA%:\system\slot-watchdog.sh"
)

echo.
echo [OK] Stable baseline restored:
echo      bootlogo = 70f389dce1b4d1e10fe41f118a2621a9
echo      stock KNULLI audio (digital volume MUST stay 0), no audio patches
echo      one-shot progress bar, ES freeze, watchdog kept
pause
