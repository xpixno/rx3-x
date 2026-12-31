@echo off
REM === Copy FLX4 template files to Raspberry Pi ===
REM Replace YOUR_PI_IP below with your Pi's IP address
REM Usage: copy-to-pi.bat

set PI_IP=YOUR_PI_IP
set PI_USER=pi
set PI_PATH=/home/%PI_USER%/rx3-pi

echo.
echo === FLX4 File Copy Script ===
echo.
echo Target: %PI_USER%@%PI_IP%:%PI_PATH%
echo.
echo If the IP is incorrect, edit this file and change PI_IP
echo.
pause

echo.
echo Copying files to Pi...
echo.

REM Copy template files
scp flx4-rx3-template.py %PI_USER%@%PI_IP%:%PI_PATH%/
if errorlevel 1 goto error

scp start-rx3-template.sh %PI_USER%@%PI_IP%:%PI_PATH%/
if errorlevel 1 goto error

scp stop-rx3-template.sh %PI_USER%@%PI_IP%:%PI_PATH%/
if errorlevel 1 goto error

scp setup-flx4.sh %PI_USER%@%PI_IP%:%PI_PATH%/
if errorlevel 1 goto error

scp asound-flx4.conf %PI_USER%@%PI_IP%:%PI_PATH%/
if errorlevel 1 goto error

scp FLX4-INSTALL.md %PI_USER%@%PI_IP%:%PI_PATH%/
if errorlevel 1 goto error

echo.
echo === Copy Complete ===
echo.
echo Next steps on the Pi:
echo 1. cd ~/rx3-pi
echo 2. chmod +x setup-flx4.sh
echo 3. ./setup-flx4.sh
echo.
pause
exit /b 0

:error
echo.
echo === Copy Failed ===
echo Check that:
echo - SCP is installed (comes with Git Bash or WinSCP)
echo - Pi is reachable at %PI_IP%
echo - SSH is enabled on the Pi
echo.
pause
exit /b 1
