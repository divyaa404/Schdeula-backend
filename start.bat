@echo off
setlocal EnableDelayedExpansion
title Schedula - AI Timetable Scheduler
color 0A

echo.
echo  =================================================================
echo   SCHEDULA - Multi-Year AI Timetable Scheduling System
echo  =================================================================
echo.

:: --- Locate Project Root Directory ------------------------------------------
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

:: --- Locate Python Executable -----------------------------------------------
set "PYTHON_EXE="

if exist "%SCRIPT_DIR%venv\Scripts\python.exe" (
    set "PYTHON_EXE=%SCRIPT_DIR%venv\Scripts\python.exe"
    echo  [OK]    Using virtual environment Python: venv\Scripts\python.exe
) else (
    echo  [INFO]  Virtual environment not detected. Searching system Python...
    where python >nul 2>&1
    if %errorlevel% equ 0 (
        echo  [INFO]  Creating virtual environment in .\venv ...
        python -m venv venv
        if exist "%SCRIPT_DIR%venv\Scripts\python.exe" (
            set "PYTHON_EXE=%SCRIPT_DIR%venv\Scripts\python.exe"
            echo  [OK]    Virtual environment created successfully.
        ) else (
            for /f "tokens=*" %%i in ('where python') do (
                if not defined PYTHON_EXE set "PYTHON_EXE=%%i"
            )
        )
    ) else (
        where py >nul 2>&1
        if %errorlevel% equ 0 (
            echo  [INFO]  Creating virtual environment using py launcher...
            py -3 -m venv venv
            if exist "%SCRIPT_DIR%venv\Scripts\python.exe" (
                set "PYTHON_EXE=%SCRIPT_DIR%venv\Scripts\python.exe"
                echo  [OK]    Virtual environment created successfully.
            )
        )
    )
)

if not defined PYTHON_EXE (
    echo.
    echo  [ERROR] Python is not installed or not in PATH!
    echo          Please install Python 3.10+ from:
    echo          https://www.python.org/downloads/
    echo          Check "Add python.exe to PATH" during installation.
    echo.
    pause
    exit /b 1
)

:: --- Activate virtual environment if present ---------------------------------
if exist "%SCRIPT_DIR%venv\Scripts\activate.bat" (
    call "%SCRIPT_DIR%venv\Scripts\activate.bat" >nul 2>&1
)

:: --- Verify Key Dependencies ------------------------------------------------
echo  [INFO]  Verifying installed dependencies...
"%PYTHON_EXE%" -c "import flask, langgraph" >nul 2>&1
if %errorlevel% neq 0 (
    echo  [INFO]  Installing required dependencies from requirements.txt...
    "%PYTHON_EXE%" -m pip install -r requirements.txt --quiet --no-warn-script-location
    if %errorlevel% neq 0 (
        echo  [WARN]  Dependency installation reported an issue. Attempting to proceed...
    ) else (
        echo  [OK]    Dependencies installed successfully.
    )
) else (
    echo  [OK]    All required dependencies verified.
)

:: --- Check Port 5000 Availability --------------------------------------------
set "PORT_PID="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5000 ^| findstr LISTENING') do (
    set "PORT_PID=%%a"
)

if defined PORT_PID (
    echo.
    echo  [WARN]  Port 5000 is currently occupied by process PID: !PORT_PID!
    echo.
    echo    [1] Restart: Stop existing process and start fresh server [Default]
    echo    [2] Open browser to the already-running Schedula instance
    echo    [3] Exit launcher
    echo.
    choice /c 123 /t 5 /d 1 /m "  Select option [auto-restarts in 5s]: "
    set "CHOICE_VAL=!errorlevel!"

    if "!CHOICE_VAL!"=="2" (
        echo  [INFO]  Opening web browser to http://127.0.0.1:5000 ...
        start "" "http://127.0.0.1:5000"
        goto :SERVER_EXIT
    )
    if "!CHOICE_VAL!"=="3" (
        goto :SERVER_EXIT
    )

    echo  [INFO]  Terminating old process PID !PORT_PID! ...
    taskkill /F /PID !PORT_PID! >nul 2>&1
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5000 ^| findstr LISTENING') do (
        taskkill /F /PID %%a >nul 2>&1
    )
    ping 127.0.0.1 -n 2 >nul
    echo  [OK]    Port 5000 freed successfully.
)

:: --- Start Schedula Flask Application ----------------------------------------
echo.
echo  =================================================================
echo   Starting Schedula server on:  http://127.0.0.1:5000
echo   Admin credentials:           username: admin   password: admin123
echo   Press Ctrl+C in this window to stop the server anytime.
echo  =================================================================
echo.

:: Automatically open browser after 2 seconds
start "" cmd /c "ping 127.0.0.1 -n 3 >nul && start http://127.0.0.1:5000"

:: Launch Flask server
"%PYTHON_EXE%" app.py

if %errorlevel% neq 0 (
    echo.
    echo  [ERROR] Schedula server exited with error code: %errorlevel%
    pause
)

:SERVER_EXIT
echo.
echo  [INFO]  Launcher finished.
