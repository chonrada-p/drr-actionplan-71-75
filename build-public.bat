@echo off
chcp 65001 >nul
cd /d "%~dp0"
title DRR27 Web - build public
where npm >nul 2>nul
if errorlevel 1 (
  echo  [!] Node.js not found. Please install Node.js LTS from https://nodejs.org
  pause
  exit /b
)
if not exist node_modules call npm install
echo  Building PUBLIC website (no admin page) into "dist-public"...
call npm run build:public
echo.
echo  ==========================================================
echo   Done. Upload everything inside "dist-public" to the web host
echo   (e.g. Netlify, GitHub Pages, or the DRR web server).
echo  ==========================================================
start "" "%~dp0dist-public"
pause
