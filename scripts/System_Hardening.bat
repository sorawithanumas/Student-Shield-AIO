@echo off
echo ===================================================
echo System Hardening - Closing Loopholes
echo ===================================================

:: Check for Administrative Privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as ADMINISTRATOR.
    pause
    exit /b
)

echo Applying system restrictions...

:: 1. ปิด Task Manager (ป้องกันการปิดสคริปต์/โปรแกรมคุม)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /t REG_DWORD /d 1 /f

:: 2. ปิด Registry Editor (regedit)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /t REG_DWORD /d 1 /f

:: 2.5 ปิด CMD (ค่า 2 = ปิด CMD แต่ยังให้ batch files ทำงานได้)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableCMD /t REG_DWORD /d 2 /f

:: 3. ปิด Control Panel และ Windows Settings
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoControlPanel /t REG_DWORD /d 1 /f

:: 4. ปิดการคลิกขวาที่หน้าจอ Desktop (No View Context Menu)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoViewContextMenu /t REG_DWORD /d 1 /f

:: 5. ปิดการใช้งาน USB Storage (Flash Drive)
:: 3 = เปิดปกติ, 4 = ปิด
reg add "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start /t REG_DWORD /d 4 /f

echo.
echo Done! System is now hardened. 
echo Students will not be able to use USBs or System Tools.
echo Restarting Explorer to apply changes...

taskkill /f /im explorer.exe
start explorer.exe

pause
