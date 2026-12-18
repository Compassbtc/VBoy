@echo off
setlocal EnableExtensions
set "DIR=%~dp0"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%DIR%XWorm-TG-Forwarder.ps1"
set "CFG=%DIR%forwarder.config.json"

net session >nul 2>&1 || ( echo Run this as Administrator. & pause & exit /b 1 )
if not exist "%SCRIPT%" ( echo XWorm-TG-Forwarder.ps1 not found next to this file. & pause & exit /b 1 )

if not exist "%CFG%" (
  if exist "%DIR%forwarder.config.example.json" (
    echo forwarder.config.json missing - creating from the example.
    copy /y "%DIR%forwarder.config.example.json" "%CFG%" >nul
  ) else (
    echo forwarder.config.json missing and no example to copy from. & pause & exit /b 1
  )
)

echo Testing Telegram wiring...
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -SelfTest
if errorlevel 1 ( echo. & echo Self-test failed - fix the config first. & pause & exit /b 1 )

echo Registering scheduled task...
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%DIR%install-task.ps1" -ScriptPath "%SCRIPT%"
if errorlevel 1 ( echo. & echo Registration failed. & pause & exit /b 1 )

schtasks /run /tn "XWormTG"
echo.
echo Installed and started. Log: %DIR%forwarder.log
pause
