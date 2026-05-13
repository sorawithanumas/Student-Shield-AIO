@echo off
echo ===================================================
echo Unlocking Personalization Settings...
echo ===================================================

:: 1. ลบ Policy ที่บังคับ Desktop Wallpaper
:: Use PowerShell to remove DisableRegistryTools first so reg.exe can function again
powershell -Command "Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'DisableRegistryTools' -ErrorAction SilentlyContinue" >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v Wallpaper /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v WallpaperStyle /f >nul 2>&1

:: 2. ลบ Policy ที่บังคับ Lock Screen
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v LockScreenImage /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImagePath /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImageStatus /f >nul 2>&1

:: 3. ปลดล็อกเมนูเปลี่ยน Wallpaper และ Themes
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" /v NoChangingWallPaper /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoThemesTab /f >nul 2>&1

:: 4. ปลดล็อกเมนูเปลี่ยน Lock Screen
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v NoChangingLockScreen /f >nul 2>&1

:: 5. รีสตาร์ท Windows Explorer
echo Restarting Windows Explorer...
taskkill /f /im explorer.exe
start explorer.exe

echo Unlocked successfully!
pause
