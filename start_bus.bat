@echo off
REM Starts the bus alert service (bus_eta) in its own window, if it is not already
REM running. Students get NO bus alert while that window is closed.
setlocal
cd /d "%~dp0"
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
if not errorlevel 1 (
    echo Bus alert service is already running.
    exit /b 0
)
if not exist bus_eta\.venv (
    echo bus_eta is not set up - run setup.bat first.
    exit /b 1
)
echo Starting the bus alert service in a new window - keep that window open.
start "SecureCampus bus_eta" cmd /k "cd bus_eta && call .venv\Scripts\activate.bat && python -m app.main"
endlocal
