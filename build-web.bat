@echo off
chcp 65001 >nul
cd /d "%~dp0"
title DRR27 Web - build
where npm >nul 2>nul
if errorlevel 1 (
  echo  [!] Node.js not found. Please install Node.js LTS from https://nodejs.org
  pause
  exit /b
)
if not exist node_modules call npm install
echo  Building website into the "dist" folder...
call npm run build
echo.
echo  ==========================================================
echo   Done. Upload everything inside the "dist" folder to the web server.
echo   (news, images and admin.html are copied automatically)
echo  ==========================================================
start "" "%~dp0dist"
pause
