@echo off
:: Check for Administrator privileges
net session >nul 2>&1
if %errorLevel% == 0 (
    echo Administrator privileges confirmed.
) else (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process '%~dpnx0' -Verb RunAs"
    exit /B
)

:: Run the PowerShell stop script located in the same folder
echo Stopping eStation...
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "Stop_eStation.ps1"

pause