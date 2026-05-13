@echo off
setlocal enabledelayedexpansion
title Student Shield AIO v1.0.0

:: ===================================================
:: Student Protection System - All In One
:: ===================================================

:AdminCheck
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as ADMINISTRATOR.
    pause
    exit /b
)

:: Auto-Run Handler (for Task Scheduler)
if "%1"=="/auto" (
    echo [AUTO] System starting in Auto-Lock mode...
    call :Log "AUTO: Auto-Lock mode started"
    call :Task_Wallpaper_Lock
    call :Task_Web_Block
    call :Task_App_Block
    call :Task_Refresh
    call :Log "AUTO: Auto-Lock mode completed"
    exit /b
)

:: Stealth Mode: Hide internal folders
attrib +h "%~dp0assets" >nul 2>&1
attrib +h "%~dp0config" >nul 2>&1
attrib +h "%~dp0scripts" >nul 2>&1
attrib +h "%~dp0logs" >nul 2>&1

:MainMenu
cls
echo ===================================================
echo       STUDENT PROTECTION SYSTEM (AIO) v1.0.0
echo ===================================================
echo [1] Lock Basics (Wallpaper ^& Games)
echo [2] Unlock Basics (Back to Normal)
echo ---------------------------------------------------
echo [3] Wallpaper ^& Themes (Lock/Unlock)
echo [4] Games ^& Apps Blocking (Lock/Unlock)
echo [5] System Hardening ^& USB (Lock/Unlock)
echo [6] Startup Settings (Auto-Run on Boot)
echo [7] Adobe Blocker (Telemetry Block)
echo ---------------------------------------------------
echo [8] Exit
echo ===================================================
set /p choice="Select an option (1-8): "

if "%choice%"=="1" goto LockAll
if "%choice%"=="2" goto UnlockAll
if "%choice%"=="3" goto MenuWallpaper
if "%choice%"=="4" goto MenuGames
if "%choice%"=="5" goto MenuHardening
if "%choice%"=="6" goto MenuStartup
if "%choice%"=="7" goto MenuAdobe
if "%choice%"=="8" exit
goto MainMenu

:: --- [6] STARTUP MENU ---
:MenuStartup
cls
set "ST_TASK=[NOT INSTALLED]"
schtasks /query /tn "StudentShield_AutoRun" >nul 2>&1 && set "ST_TASK=[INSTALLED]"

echo ===================================================
echo       STARTUP ^& PERSISTENCE MANAGEMENT
echo ===================================================
echo  [INFO] Ensures the protection runs every time 
echo         the computer starts and user logs in.
echo ---------------------------------------------------
echo   Feature              Status
echo ---------------------------------------------------
echo  [1] Auto-Startup Task: %ST_TASK%
echo ---------------------------------------------------
echo  [2] Install Auto-Startup (Highest Privileges)
echo  [3] Remove Auto-Startup
echo  [4] Back to Main Menu
echo ===================================================
set /p subchoice="Select (1-4): "

if "%subchoice%"=="1" goto ToggleStartup
if "%subchoice%"=="2" (call :Task_Startup_Install & pause & goto MenuStartup)
if "%subchoice%"=="3" (call :Task_Startup_Remove & pause & goto MenuStartup)
if "%subchoice%"=="4" goto MainMenu
goto MenuStartup

:ToggleStartup
if "%ST_TASK%"=="[NOT INSTALLED]" (call :Task_Startup_Install) else (call :Task_Startup_Remove)
pause
goto MenuStartup

:Task_Startup_Install
echo Installing Startup Task...
:: This creates a task that runs the script automatically on Logon with Admin rights
schtasks /create /tn "StudentShield_AutoRun" /tr "'%~f0' /auto" /sc onlogon /rl highest /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] Auto-Startup installed successfully!
) else (
    echo [ERROR] Failed to install Startup Task.
)
goto :eof

:Task_Startup_Remove
echo Removing Startup Task...
schtasks /delete /tn "StudentShield_AutoRun" /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] Auto-Startup removed.
) else (
    echo [ERROR] Task not found or could not be removed.
)
goto :eof

:: --- [1] LOCK BASICS ---
:LockAll
echo.
echo Applying Basic Protection...
call :Log "ACTION: Lock Basics started"
call :Task_Wallpaper_Lock
call :Task_Web_Block
call :Task_App_Block
call :Task_Refresh
call :Log "ACTION: Lock Basics completed"
echo.
echo [DONE] Basic protection applied!
pause
goto MainMenu

:: --- [2] UNLOCK BASICS ---
:UnlockAll
call :PINCheck
if "!PIN_OK!"=="0" goto MainMenu
echo.
echo Removing Basic Protections...
call :Log "ACTION: Unlock Basics started"
call :Task_Wallpaper_Unlock
call :Task_Web_Unlock
call :Task_App_Unlock
call :Task_Refresh
call :Log "ACTION: Unlock Basics completed"
echo.
echo [DONE] Basic protections removed!
pause
goto MainMenu

:: --- [3] WALLPAPER MENU ---
:MenuWallpaper
cls

:: Check Status
set "ST_WP=[UNLOCKED]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" /v NoChangingWallPaper 2>nul | find /i "0x1" >nul && set "ST_WP=[LOCKED]"

echo ===================================================
echo       WALLPAPER ^& THEMES MANAGEMENT
echo ===================================================
echo   Feature              Status
echo ---------------------------------------------------
echo  [1] Wallpaper ^& Themes : %ST_WP%
echo ---------------------------------------------------
echo  [2] Lock Wallpaper ^& Disable Themes
echo  [3] Unlock Wallpaper ^& Enable Themes
echo  [4] Back to Main Menu
echo ===================================================
set /p subchoice="Select (1-4): "

if "%subchoice%"=="1" goto ToggleWP
if "%subchoice%"=="2" (call :Task_Wallpaper_Lock & call :Task_Refresh & pause & goto MenuWallpaper)
if "%subchoice%"=="3" (call :Task_Wallpaper_Unlock & call :Task_Refresh & pause & goto MenuWallpaper)
if "%subchoice%"=="4" goto MainMenu
goto MenuWallpaper

:ToggleWP
if "%ST_WP%"=="[UNLOCKED]" (call :Task_Wallpaper_Lock) else (call :Task_Wallpaper_Unlock)
call :Task_Refresh
goto MenuWallpaper

:: --- [4] GAMES MENU ---
:MenuGames
cls

:: Check Status
set "ST_WEB=[UNLOCKED]"
findstr /C:"# [STUDENT-GAME-BLOCK]" "%windir%\system32\drivers\etc\hosts" >nul 2>&1 && set "ST_WEB=[BLOCKED]"

set "ST_APP=[UNLOCKED]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v DisallowRun 2>nul | find /i "0x1" >nul && set "ST_APP=[BLOCKED]"

echo ===================================================
echo       GAMES ^& APPS MANAGEMENT
echo ===================================================
echo  [INFO] Web Games: Blocks websites via Hosts file.
echo         Apps (.exe): Blocks specific desktop applications.
echo ---------------------------------------------------
echo   Feature              Status
echo ---------------------------------------------------
echo  [1] Web Games Block  : %ST_WEB%
echo  [2] Apps (.exe) Block: %ST_APP%
echo ---------------------------------------------------
echo  [3] Block All Games ^& Apps
echo  [4] Unblock All Games ^& Apps
echo  [5] Edit Blocked Websites List
echo  [6] Edit Blocked Apps List
echo  [7] Back to Main Menu
echo ===================================================
set /p subchoice="Select (1-7): "

if "%subchoice%"=="1" goto ToggleWeb
if "%subchoice%"=="2" goto ToggleApp
if "%subchoice%"=="3" (call :Task_Web_Block & call :Task_App_Block & call :Task_Refresh & pause & goto MenuGames)
if "%subchoice%"=="4" (call :Task_Web_Unlock & call :Task_App_Unlock & call :Task_Refresh & pause & goto MenuGames)
if "%subchoice%"=="5" (notepad "%~dp0config\blacklist_domains.txt" & goto MenuGames)
if "%subchoice%"=="6" (notepad "%~dp0config\blacklist_apps.txt" & goto MenuGames)
if "%subchoice%"=="7" goto MainMenu
goto MenuGames

:ToggleWeb
if "%ST_WEB%"=="[UNLOCKED]" (call :Task_Web_Block) else (call :Task_Web_Unlock)
call :Task_Refresh
goto MenuGames

:ToggleApp
if "%ST_APP%"=="[UNLOCKED]" (call :Task_App_Block) else (call :Task_App_Unlock)
call :Task_Refresh
goto MenuGames

:: --- [5] HARDENING MENU ---
:MenuHardening
cls

:: Check Status
set "ST_TM=[ALLOWED]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr 2>nul | find /i "0x1" >nul && set "ST_TM=[BLOCKED]"

set "ST_REG=[ALLOWED]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools 2>nul | find /i "0x1" >nul && set "ST_REG=[BLOCKED]"

set "ST_CMD=[ALLOWED]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableCMD 2>nul | find /i "0x2" >nul && set "ST_CMD=[BLOCKED]"

set "ST_CP=[ALLOWED]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoControlPanel 2>nul | find /i "0x1" >nul && set "ST_CP=[BLOCKED]"

set "ST_USB=[ALLOWED]"
reg query "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start 2>nul | find /i "0x4" >nul && set "ST_USB=[BLOCKED]"

echo  =======================================================
echo  +             SYSTEM HARDENING MANAGEMENT             +
echo  =======================================================
echo  + [INFO] Advanced security to prevent tampering:      +
echo  +  - Tools: Blocks TaskMgr, RegEdit, CMD, Control P.  +
echo  +  - USB: Blocks Flash Drives (Mice/KBs still work).  +
echo  -------------------------------------------------------
echo  +  Feature                          Status            +
echo  -------------------------------------------------------
echo  + [1] Task Manager               : %ST_TM%         +
echo  + [2] Registry Editor            : %ST_REG%         +
echo  + [3] Command Prompt             : %ST_CMD%         +
echo  + [4] Control Panel              : %ST_CP%         +
echo  + [5] USB Storage                : %ST_USB%         +
echo  -------------------------------------------------------
echo  + [6] Enable All Hardening (Lock All)                 +
echo  + [7] Disable All Hardening (Normal Mode)             +
echo  + [8] Back to Main Menu                               +
echo  =======================================================
echo.
set /p subchoice="  Select (1-8): "

if "%subchoice%"=="1" goto ToggleTM
if "%subchoice%"=="2" goto ToggleReg
if "%subchoice%"=="3" goto ToggleCMD
if "%subchoice%"=="4" goto ToggleCP
if "%subchoice%"=="5" goto ToggleUSB
if "%subchoice%"=="6" (call :Task_Hardening_Lock & call :Task_Refresh & pause & goto MenuHardening)
if "%subchoice%"=="7" (call :Task_Hardening_Unlock & call :Task_Refresh & pause & goto MenuHardening)
if "%subchoice%"=="8" goto MainMenu
goto MenuHardening

:ToggleTM
if "%ST_TM%"=="[ALLOWED]" (reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /t REG_DWORD /d 1 /f >nul) else (reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /f >nul 2>&1)
call :Task_Refresh
goto MenuHardening

:ToggleReg
if "%ST_REG%"=="[ALLOWED]" (reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /t REG_DWORD /d 1 /f >nul) else (powershell -Command "Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'DisableRegistryTools' -ErrorAction SilentlyContinue" >nul 2>&1)
call :Task_Refresh
goto MenuHardening

:ToggleCMD
if "%ST_CMD%"=="[ALLOWED]" (reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableCMD /t REG_DWORD /d 2 /f >nul) else (reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableCMD /f >nul 2>&1)
call :Task_Refresh
goto MenuHardening

:ToggleCP
if "%ST_CP%"=="[ALLOWED]" (reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoControlPanel /t REG_DWORD /d 1 /f >nul) else (reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoControlPanel /f >nul 2>&1)
call :Task_Refresh
goto MenuHardening

:ToggleUSB
if "%ST_USB%"=="[ALLOWED]" (reg add "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start /t REG_DWORD /d 4 /f >nul) else (reg add "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start /t REG_DWORD /d 3 /f >nul)
call :Task_Refresh
goto MenuHardening

:: ===================================================
:: TASKS FUNCTIONS
:: ===================================================

:Task_Wallpaper_Lock
echo Locking Wallpaper...
set "DESKTOP_IMG=%~dp0assets\images\desktop.png"
set "LOCKSCREEN_IMG=%~dp0assets\images\lockscreen.png"

:: Verify images
if not exist "%DESKTOP_IMG%" echo [WARN] Desktop image not found!
if not exist "%LOCKSCREEN_IMG%" echo [WARN] Lockscreen image not found!

reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v Wallpaper /t REG_SZ /d "%DESKTOP_IMG%" /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v WallpaperStyle /t REG_SZ /d "2" /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v LockScreenImage /t REG_SZ /d "%LOCKSCREEN_IMG%" /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImagePath /t REG_SZ /d "%LOCKSCREEN_IMG%" /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImageStatus /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" /v NoChangingWallPaper /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoThemesTab /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v NoChangingLockScreen /t REG_DWORD /d 1 /f >nul
goto :eof

:Task_Wallpaper_Unlock
echo Unlocking Wallpaper...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v Wallpaper /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v WallpaperStyle /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v LockScreenImage /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImagePath /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImageStatus /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" /v NoChangingWallPaper /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoThemesTab /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v NoChangingLockScreen /f >nul 2>&1
goto :eof

:Task_Web_Block
echo Blocking Web Games...
set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "MARKER=# [STUDENT-GAME-BLOCK]"

:: Force Unlock Hosts File
attrib -r -s -h "%HOSTS_PATH%" >nul 2>&1
takeown /f "%HOSTS_PATH%" /a >nul 2>&1
icacls "%HOSTS_PATH%" /grant administrators:F >nul 2>&1

if exist "%~dp0config\blacklist_domains.txt" (
    for /f "usebackq tokens=*" %%D in ("%~dp0config\blacklist_domains.txt") do (
        findstr /C:"127.0.0.1 %%D" "%HOSTS_PATH%" >nul
        if errorlevel 1 echo 127.0.0.1 %%D %MARKER% >> "%HOSTS_PATH%"
    )
) else (
    echo [ERROR] blacklist_domains.txt not found!
)
goto :eof

:Task_Web_Unlock
echo Unblocking Web Games...
set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "TEMP_HOSTS=%temp%\hosts_temp"
if exist "%HOSTS_PATH%" (
    findstr /V /C:"# [STUDENT-GAME-BLOCK]" "%HOSTS_PATH%" > "%TEMP_HOSTS%"
    copy /y "%TEMP_HOSTS%" "%HOSTS_PATH%" >nul
    del "%TEMP_HOSTS%"
)
goto :eof

:Task_App_Block
echo Blocking Applications...
set "REG_EXP=HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
reg add "%REG_EXP%" /v DisallowRun /t REG_DWORD /d 1 /f >nul
set i=1
if exist "%~dp0config\blacklist_apps.txt" (
    for /f "usebackq tokens=*" %%E in ("%~dp0config\blacklist_apps.txt") do (
        reg add "%REG_EXP%\DisallowRun" /v "!i!" /t REG_SZ /d "%%E" /f >nul
        set /a i+=1
    )
) else (
    echo [ERROR] blacklist_apps.txt not found!
)
goto :eof

:Task_App_Unlock
echo Unblocking Applications...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\DisallowRun" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v DisallowRun /t REG_DWORD /d 0 /f >nul
goto :eof

:Task_Hardening_Lock
echo Hardening System...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableCMD /t REG_DWORD /d 2 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoControlPanel /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoViewContextMenu /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start /t REG_DWORD /d 4 /f >nul
goto :eof

:Task_Hardening_Unlock
echo Disabling Hardening...
:: Use PowerShell to remove DisableRegistryTools first so reg.exe can function again
powershell -Command "Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'DisableRegistryTools' -ErrorAction SilentlyContinue" >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableCMD /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoControlPanel /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoViewContextMenu /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
goto :eof

:Task_Refresh
echo Refreshing System (Explorer ^& DNS)...
ipconfig /flushdns >nul
RUNDLL32.EXE user32.dll,UpdatePerUserSystemParameters >nul
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
goto :eof

:: ===================================================
:: [7] ADOBE BLOCKER MENU
:: ===================================================
:MenuAdobe
cls
set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "ADOBE_SRC=%~dp0assets\hosts"

:: Check Status
set "ST_ADOBE=[NOT APPLIED]"
findstr /C:"# START - Adobe Blocklist" "%HOSTS_PATH%" >nul 2>&1 && set "ST_ADOBE=[APPLIED]"

echo ===================================================
echo       ADOBE TELEMETRY BLOCKER
echo ===================================================
echo  [INFO] Merges the Adobe blocklist into the
echo         system hosts file to block telemetry.
echo ---------------------------------------------------
echo   Status: %ST_ADOBE%
echo ---------------------------------------------------
echo  [1] Apply Adobe Blocklist
echo  [2] Remove Adobe Blocklist
echo  [3] Back to Main Menu
echo ===================================================
set /p subchoice="Select (1-3): "

if "%subchoice%"=="1" (call :Task_Adobe_Block & pause & goto MenuAdobe)
if "%subchoice%"=="2" (call :Task_Adobe_Unblock & pause & goto MenuAdobe)
if "%subchoice%"=="3" goto MainMenu
goto MenuAdobe

:Task_Adobe_Block
echo Applying Adobe Blocklist...
set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "ADOBE_SRC=%~dp0assets\hosts"

if not exist "%ADOBE_SRC%" (
    echo [ERROR] Adobe hosts file not found: %ADOBE_SRC%
    goto :eof
)

:: Check if already applied
findstr /C:"# START - Adobe Blocklist" "%HOSTS_PATH%" >nul 2>&1
if %errorlevel% equ 0 (
    echo [INFO] Adobe Blocklist already applied. Skipping.
    goto :eof
)

:: Force Unlock Hosts File
attrib -r -s -h "%HOSTS_PATH%" >nul 2>&1
takeown /f "%HOSTS_PATH%" /a >nul 2>&1
icacls "%HOSTS_PATH%" /grant administrators:F >nul 2>&1

:: Append Adobe blocklist
echo.>> "%HOSTS_PATH%"
type "%ADOBE_SRC%" >> "%HOSTS_PATH%"
ipconfig /flushdns >nul
call :Log "ACTION: Adobe Blocklist applied"
echo [SUCCESS] Adobe Blocklist applied!
goto :eof

:Task_Adobe_Unblock
echo Removing Adobe Blocklist...
set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "TEMP_HOSTS=%temp%\hosts_adobe_temp"

:: Force Unlock Hosts File
attrib -r -s -h "%HOSTS_PATH%" >nul 2>&1
takeown /f "%HOSTS_PATH%" /a >nul 2>&1
icacls "%HOSTS_PATH%" /grant administrators:F >nul 2>&1

:: Remove lines between START and END markers
set "INSIDE_BLOCK=0"
if exist "%TEMP_HOSTS%" del "%TEMP_HOSTS%"
for /f "usebackq delims=" %%L in ("%HOSTS_PATH%") do (
    echo %%L | findstr /C:"# START - Adobe Blocklist" >nul 2>&1
    if !errorlevel! equ 0 set "INSIDE_BLOCK=1"
    if "!INSIDE_BLOCK!"=="0" echo %%L>> "%TEMP_HOSTS%"
    echo %%L | findstr /C:"# END - Adobe Blocklist" >nul 2>&1
    if !errorlevel! equ 0 set "INSIDE_BLOCK=0"
)
copy /y "%TEMP_HOSTS%" "%HOSTS_PATH%" >nul
del "%TEMP_HOSTS%"
ipconfig /flushdns >nul
call :Log "ACTION: Adobe Blocklist removed"
echo [SUCCESS] Adobe Blocklist removed!
goto :eof

:: ===================================================
:: UTILITY FUNCTIONS
:: ===================================================

:PINCheck
set "PIN_OK=0"
set "PIN_FILE=%~dp0config\admin_pin.txt"
set "ADMIN_PIN=1234"
if exist "%PIN_FILE%" (
    for /f "usebackq tokens=*" %%P in ("%PIN_FILE%") do set "ADMIN_PIN=%%P"
)
echo.
set /p "USER_PIN=Enter Admin PIN: "
if "!USER_PIN!"=="!ADMIN_PIN!" (
    set "PIN_OK=1"
    call :Log "SECURITY: PIN authentication successful"
) else (
    echo [ERROR] Wrong PIN!
    call :Log "SECURITY: Failed PIN attempt"
    pause
)
goto :eof

:Log
set "LOG_DIR=%~dp0logs"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"
echo [%date% %time%] %~1 >> "%LOG_DIR%\shield.log"
goto :eof
