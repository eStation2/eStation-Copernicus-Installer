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

:: Run the PowerShell script located in the same folder
echo Starting Installer...
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "Installer.ps1"

pause