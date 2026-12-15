@echo off
chcp 65001 >nul
cd /d "%~dp0"
title DRR27 Web - localhost
where npm >nul 2>nul
if errorlevel 1 (
  echo.
  echo  [!] Node.js not found. Please install Node.js LTS from https://nodejs.org
  echo      then run this file again.
  echo.
  pause
  exit /b
)
netstat -ano | findstr /R /C:":8185 .*LISTENING" >nul
if not errorlevel 1 (
  echo  Website is already running. Opening browser...
  start "" http://localhost:8185/drr-actionplan/admin.html
  timeout /t 2 >nul
  exit /b
)
if not exist node_modules (
  echo  Installing packages for the first time, please wait...
  call npm install
)
echo.
echo  ==========================================================
echo   Website : http://localhost:8185/drr-actionplan/
echo   Admin   : http://localhost:8185/drr-actionplan/admin.html
echo   Keep this window open while using the website.
echo   Close this window (or press Ctrl+C) to stop.
echo  ==========================================================
echo.
call npm run dev -- --port 8185 --strictPort --open /drr-actionplan/admin.html
pause
