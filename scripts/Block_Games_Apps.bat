@echo off
setlocal enabledelayedexpansion

echo ===================================================
echo Blocking Game Applications (.exe)
echo ===================================================

:: Check for Administrative Privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as ADMINISTRATOR.
    pause
    exit /b
)

set "REG_PATH=HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
set "DISALLOW_PATH=%REG_PATH%\DisallowRun"

:: 1. Enable DisallowRun Policy
reg add "%REG_PATH%" /v DisallowRun /t REG_DWORD /d 1 /f >nul

echo Checking and blocking applications...

:: Function to block EXE
:: Usage: call :BlockExe "filename.exe"
goto :StartBlocking

:BlockExe
set "EXE_NAME=%~1"
:: Check if already blocked
reg query "%DISALLOW_PATH%" /f "%EXE_NAME%" >nul 2>&1
if %errorLevel% neq 0 (
    :: Find the next available index number
    set index=1
    :find_next
    reg query "%DISALLOW_PATH%" /v "!index!" >nul 2>&1
    if %errorLevel% equ 0 (
        set /a index+=1
        goto :find_next
    )
    reg add "%DISALLOW_PATH%" /v "!index!" /t REG_SZ /d "%EXE_NAME%" /f >nul
    echo Blocked: %EXE_NAME% (Index: !index!)
) else (
    echo Already blocked: %EXE_NAME%
)
goto :eof

:StartBlocking
if not exist "%~dp0..\config\blacklist_apps.txt" (
    echo [ERROR] blacklist_apps.txt not found in config folder!
    pause
    exit /b
)

for /f "usebackq tokens=*" %%E in ("%~dp0..\config\blacklist_apps.txt") do (
    call :BlockExe "%%E"
)

:: --- Protection (Optional: Prevents student from editing registry) ---
:: reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /t REG_DWORD /d 1 /f

echo.
echo Done! Changes will take effect after restart or restarting Explorer.
echo Restarting Explorer now...
taskkill /f /im explorer.exe
start explorer.exe
pause
