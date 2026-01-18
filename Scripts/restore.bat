@echo off
chcp 65001 >nul
title CLT Optimizer — Restore
color 0C

echo ===============================
echo   CLT OPTIMIZER - RESTORE
echo ===============================
echo.

if exist "%~dp0backup\visualeffects.reg" (
    echo Restoring visual effects...
    reg import "%~dp0backup\visualeffects.reg" >nul 2>&1
    echo Visual effects restored.
) else (
    echo No visualeffects backup found.
)

if exist "%~dp0backup\gamedvr.reg" (
    echo Restoring GameDVR settings...
    reg import "%~dp0backup\gamedvr.reg" >nul 2>&1
) else (
    echo No gamedvr backup found.
)

if exist "%~dp0backup\multimedia.reg" (
    echo Restoring multimedia profile...
    reg import "%~dp0backup\multimedia.reg" >nul 2>&1
) else (
    echo No multimedia backup found.
)

if exist "%~dp0backup\desktop.reg" (
    echo Restoring desktop settings...
    reg import "%~dp0backup\desktop.reg" >nul 2>&1
) else (
    echo No desktop backup found.
)

if exist "%~dp0backup\powerplan_backup.txt" (
    echo Attempting to restore previous power plan...
    for /f "usebackq tokens=*" %%A in ("%~dp0backup\powerplan_backup.txt") do set OLD_PLAN=%%A
    rem 
    for /f "tokens=4 delims= " %%x in ("%OLD_PLAN%") do set PLAN_GUID=%%x
    if defined PLAN_GUID (
        powercfg -setactive %%PLAN_GUID%% >nul 2>&1
        echo Previous power plan restored.
    ) else (
        echo Could not parse previous power plan; setting Balanced.
        powercfg -setactive SCHEME_BALANCED >nul 2>&1
    )
) else (
    echo No power plan backup found. Setting Balanced.
    powercfg -setactive SCHEME_BALANCED >nul 2>&1
)

echo.
echo ===============================
echo Restore completed. A restart is recommended.
echo ===============================
pause
