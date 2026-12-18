@echo off
setlocal
net session >nul 2>&1 || ( echo Run this as Administrator. & pause & exit /b 1 )
schtasks /end /tn "XWormTG" >nul 2>&1
schtasks /delete /tn "XWormTG" /f
echo Task removed.
pause
