@echo off
chcp 65001 >nul
cd /d "%~dp0"
title DRR27 Web - publish to GitHub
set REPO=https://github.com/chonrada-p/drr-actionplan-71-75.git

where git >nul 2>nul
if errorlevel 1 (
  echo.
  echo  [!] Git not found. Please install Git from https://git-scm.com/download/win
  echo      then run this file again.
  echo.
  pause
  exit /b
)

if not exist .git (
  echo  First time setup...
  git init
  git remote add origin %REPO%
)
git config core.autocrlf true

echo.
echo  Saving changes...
git add -A
git commit -m "Update website %date% %time%"
git branch -M main

echo.
echo  Uploading to GitHub (a GitHub sign-in window may appear)...
git push -u origin main
if errorlevel 1 (
  echo.
  echo  Remote already has files - merging them first...
  git pull origin main --allow-unrelated-histories --no-edit
  git push -u origin main
)

echo.
echo  ==========================================================
echo   Done. GitHub will build and publish the website in 1-2 minutes:
echo   https://chonrada-p.github.io/drr-actionplan-71-75/
echo   (Progress: https://github.com/chonrada-p/drr-actionplan-71-75/actions)
echo  ==========================================================
echo.
pause
