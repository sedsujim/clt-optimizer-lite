@echo off
chcp 65001 >nul
title CLT Optimizer — Safe Optimize
color 0A

echo ===============================
echo   CLT OPTIMIZER - SAFE MODE
echo ===============================
echo.

if not exist "%~dp0backup" mkdir "%~dp0backup"
if not exist "%~dp0logs" mkdir "%~dp0logs"

for /f "tokens=1-4 delims=/ " %%a in ('date /t') do set D=%%d-%%b-%%c
for /f "tokens=1-2 delims=: " %%a in ('time /t') do set T=%%a%%b
set LOG=%~dp0logs\safe_%D%_%T%.log

echo CLT Safe Optimize Log > "%LOG%"
echo Started at %date% %time% >> "%LOG%"

echo --- System info --- >> "%LOG%"
systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"Total Physical Memory" >> "%LOG%"

echo Screen resolution: >> "%LOG%"
powershell -command "Add-Type -AssemblyName System.Windows.Forms; $r=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; Write-Output ($r.Width + 'x' + $r.Height)" >> "%LOG%"

echo [1/5] Cleaning temporary files... >> "%LOG%"
echo Deleting %%TEMP%% contents... >> "%LOG%"
del /s /f /q "%TEMP%\*" >nul 2>&1
del /s /f /q "C:\Windows\Temp\*" >nul 2>&1
echo Done. >> "%LOG%"

echo [2/5] Saving current power plan and switching to High Performance... >> "%LOG%"
powercfg -getactivescheme > "%~dp0backup\powerplan_backup.txt"
rem 
powercfg -setactive SCHEME_MIN >nul 2>&1 || echo Could not set SCHEME_MIN >> "%LOG%"
echo Power plan change attempted. >> "%LOG%"

echo [3/5] Backing up and adjusting visual effects... >> "%LOG%"
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "%~dp0backup\visualeffects.reg" >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul 2>&1
echo Visual effects set to 'Adjust for best performance'. >> "%LOG%"

echo [4/5] Flushing DNS cache... >> "%LOG%"
ipconfig /flushdns >nul 2>&1
echo DNS flushed. >> "%LOG%"

echo [5/5] Recording disk free space... >> "%LOG%"
wmic logicaldisk get Caption,FreeSpace,Size >> "%LOG%"

echo.
echo ===============================
echo Optimization completed (safe).
echo A restart is recommended for full effect.
echo Logs saved to: %LOG%
echo Backups saved to: "%~dp0backup"
echo ===============================
pause
