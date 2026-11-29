@echo off
setlocal EnableDelayedExpansion
title Schedula - Stop Server
color 0C

echo.
echo  =================================================================
echo   SCHEDULA - Stopping Timetable Server [Port 5000]
echo  =================================================================
echo.

set "STOPPED=0"
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5000 ^| findstr LISTENING') do (
    if not "%%a"=="" (
        set "STOPPED=1"
        echo  [INFO] Found active process on port 5000 - PID %%a
        echo  [INFO] Stopping process %%a ...
        taskkill /F /PID %%a >nul 2>&1
        if !errorlevel! equ 0 (
            echo  [OK]   Successfully stopped process %%a.
        ) else (
            echo  [WARN] Failed to terminate PID %%a. Administrator privileges may be required.
        )
    )
)

if "!STOPPED!"=="0" (
    echo  [INFO] No active Schedula server detected on port 5000.
) else (
    echo.
    echo  [OK]   Schedula server has been stopped.
)

echo.
ping 127.0.0.1 -n 3 >nul
