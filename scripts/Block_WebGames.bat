@echo off
setlocal enabledelayedexpansion

echo ===================================================
echo Blocking Online Game Websites (Smart Mode)
echo ===================================================

:: Check for Administrative Privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as ADMINISTRATOR.
    pause
    exit /b
)

set "HOSTS_PATH=%windir%\system32\drivers\etc\hosts"
set "MARKER=# [STUDENT-GAME-BLOCK]"

:: Force Unlock Hosts File
attrib -r -s -h "%HOSTS_PATH%" >nul 2>&1
takeown /f "%HOSTS_PATH%" /a >nul 2>&1
icacls "%HOSTS_PATH%" /grant administrators:F >nul 2>&1

:: Backup existing hosts file
if not exist "%HOSTS_PATH%.bak" (
    echo Creating backup at %HOSTS_PATH%.bak
    copy /y "%HOSTS_PATH%" "%HOSTS_PATH%.bak" >nul
)

echo Checking and adding missing entries...

:: Function to add entry if not exists
:: Usage: call :AddEntry domain
goto :StartAdding

:AddEntry
set "DOMAIN=%~1"
findstr /C:"127.0.0.1 %DOMAIN%" "%HOSTS_PATH%" >nul
if errorlevel 1 (
    echo Adding: %DOMAIN%
    echo 127.0.0.1 %DOMAIN% %MARKER% >> "%HOSTS_PATH%"
) else (
    echo Already exists: %DOMAIN%
)
goto :eof

:StartAdding
if not exist "%~dp0..\config\blacklist_domains.txt" (
    echo [ERROR] blacklist_domains.txt not found in config folder!
    pause
    exit /b
)

for /f "usebackq tokens=*" %%D in ("%~dp0..\config\blacklist_domains.txt") do (
    call :AddEntry "%%D"
)

:: Flush DNS Cache
ipconfig /flushdns >nul

echo.
echo Done! Only missing websites were added.
echo Each entry is marked with %MARKER% for easy identification.
pause
