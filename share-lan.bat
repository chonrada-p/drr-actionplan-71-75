@echo off
chcp 65001 >nul
cd /d "%~dp0"
title DRR27 Web - share on local network
where npm >nul 2>nul
if errorlevel 1 (
  echo  [!] Node.js not found. Please install Node.js LTS from https://nodejs.org
  pause
  exit /b
)
netstat -ano | findstr /R /C:":8185 .*LISTENING" >nul
if not errorlevel 1 (
  echo.
  echo  [!] The website is already running in another window.
  echo      Close that window first, then run this file again.
  echo.
  pause
  exit /b
)
if not exist node_modules call npm install
echo.
echo  ==========================================================
echo   Share with people on the SAME network (office Wi-Fi / LAN)
echo   Send them the address on the "Network:" line shown below
echo   (looks like http://192.168.x.x:8185/drr-actionplan/)
echo.
echo   * If Windows asks about the firewall, click "Allow" (Private networks).
echo   * Others can see the site only while this window stays open
echo     and this computer is on.
echo  ==========================================================
echo.
call npm run dev -- --host --port 8185 --strictPort --open /drr-actionplan/
pause
