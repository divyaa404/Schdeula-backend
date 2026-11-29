@echo off
title Schedula - Stop Docker Container
color 0C

echo.
echo  =================================================================
echo   SCHEDULA - Stopping Docker Container
echo  =================================================================
echo.

cd /d "%~dp0"
echo  [INFO] Stopping Schedula docker container...
docker compose down
if %errorlevel% equ 0 (
    echo  [OK]   Schedula Docker container stopped successfully.
) else (
    echo  [WARN] docker compose down failed. Attempting direct container stop...
    docker stop schedula_app >nul 2>&1
    docker rm schedula_app >nul 2>&1
    echo  [OK]   Container stopped.
)

echo.
timeout /t 3 /nobreak >nul
