@echo off
schtasks /end /tn "XWormTG" 2>nul
schtasks /delete /tn "XWormTG" /f
echo Removed.
pause
