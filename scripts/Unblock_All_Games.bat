@echo off
setlocal enabledelayedexpansion

echo ===================================================
echo Unblocking All Games and Websites...
echo ===================================================

:: Check for Administrative Privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as ADMINISTRATOR.
    pause
    exit /b
)

:: --- 1. Unblock Websites (Clean up hosts file) ---
echo Cleaning up hosts file...
set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "TEMP_HOSTS=%temp%\hosts_temp"
set "MARKER=# [STUDENT-GAME-BLOCK]"

if exist "%HOSTS_PATH%" (
    :: Create a new hosts file without the blocked entries
    findstr /V /C:"%MARKER%" "%HOSTS_PATH%" > "%TEMP_HOSTS%"
    copy /y "%TEMP_HOSTS%" "%HOSTS_PATH%" >nul
    del "%TEMP_HOSTS%"
    echo [+] Websites unblocked.
)

:: --- 2. Unblock Applications & System Tools ---
echo Resetting Registry policies...
set "REG_PATH=HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
set "DISALLOW_PATH=%REG_PATH%\DisallowRun"

:: Delete DisallowRun
reg delete "%DISALLOW_PATH%" /f >nul 2>&1
reg add "%REG_PATH%" /v DisallowRun /t REG_DWORD /d 0 /f >nul

echo [+] Applications unblocked.

:: --- 3. Refresh System ---
echo Refreshing system settings...
ipconfig /flushdns >nul

echo Restarting Windows Explorer...
taskkill /f /im explorer.exe
start explorer.exe

echo.
echo ===================================================
echo DONE! Everything has been unblocked.
echo ===================================================
pause
