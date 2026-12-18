@echo off
setlocal EnableExtensions
set "DIR=%~dp0"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%DIR%XWorm-TG-Forwarder.ps1"
set "CFG=%DIR%forwarder.config.json"

net session >nul 2>&1 || ( echo Run this as Administrator. & pause & exit /b 1 )
if not exist "%SCRIPT%" ( echo XWorm-TG-Forwarder.ps1 not found next to this file. & pause & exit /b 1 )
if not exist "%CFG%" (
  echo Copy forwarder.config.example.json to forwarder.config.json and fill Token + ChatId.
  pause & exit /b 1
)
findstr /c:"AAH" "%CFG%" >nul || echo WARNING: Token still looks like a placeholder.
findstr /c:"1234567890" "%CFG%" >nul || echo WARNING: ChatId still looks like a placeholder.

echo Testing Telegram wiring...
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -SelfTest
if errorlevel 1 ( echo. & echo Self-test failed - fix the config first. & pause & exit /b 1 )

schtasks /create /tn "XWormTG" /sc onlogon /rl highest /f ^
 /tr "\"%PS%\" -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"%SCRIPT%\""
if errorlevel 1 ( echo schtasks failed. & pause & exit /b 1 )

schtasks /run /tn "XWormTG"
echo.
echo Installed and started. Log: %DIR%forwarder.log
pause
