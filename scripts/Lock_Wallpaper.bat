@echo off
setlocal enabledelayedexpansion

:: ===================================================
:: Project: Student Protection System
:: Description: Lock Wallpaper & Personalization Settings
:: ===================================================

echo ---------------------------------------------------
echo [SYSTEM] Starting Wallpaper Protection...
echo ---------------------------------------------------

:: 1. Check for Administrative Privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as ADMINISTRATOR.
    pause
    exit /b
)

:: 2. Configuration & Paths
set "IMG_DIR=%~dp0..\assets\images"
set "DESKTOP_IMG=%IMG_DIR%\desktop.png"
set "LOCKSCREEN_IMG=%IMG_DIR%\lockscreen.png"

:: Verify images existence
if not exist "%DESKTOP_IMG%" (
    echo [WARNING] Desktop image NOT found: %DESKTOP_IMG%
)
if not exist "%LOCKSCREEN_IMG%" (
    echo [WARNING] Lock screen image NOT found: %LOCKSCREEN_IMG%
)

:: 3. Apply Registry Policies
echo [1/3] Applying Wallpaper Policies...

:: Desktop Wallpaper
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v Wallpaper /t REG_SZ /d "%DESKTOP_IMG%" /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v WallpaperStyle /t REG_SZ /d "2" /f >nul

:: Lock Screen Image (Personalization & CSP)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v LockScreenImage /t REG_SZ /d "%LOCKSCREEN_IMG%" /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImagePath /t REG_SZ /d "%LOCKSCREEN_IMG%" /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImageStatus /t REG_DWORD /d 1 /f >nul

echo [2/3] Restricting Personalization Menus...

:: Disable Changing Wallpaper & Themes
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" /v NoChangingWallPaper /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoThemesTab /t REG_DWORD /d 1 /f >nul

:: Disable Changing Lock Screen
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v NoChangingLockScreen /t REG_DWORD /d 1 /f >nul

echo [3/3] Finalizing Security...

:: Hide the current folder
attrib +h "%~dp0." >nul

:: Refresh System Settings
RUNDLL32.EXE user32.dll,UpdatePerUserSystemParameters >nul

:: Restart Explorer to apply all changes
echo [INFO] Restarting Windows Explorer...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe

echo ---------------------------------------------------
echo [SUCCESS] System is now locked and protected.
echo ---------------------------------------------------
pause
