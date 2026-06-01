@echo off
setlocal EnableExtensions
title Cold Tweaks 3D Website
cd /d "%~dp0"

set "NODE_EXE="
set "NPM_CLI="

for /f "delims=" %%I in ('where node 2^>nul') do (
  if not defined NODE_EXE set "NODE_EXE=%%I"
)

if not defined NODE_EXE if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
if not defined NODE_EXE if exist "%ProgramFiles(x86)%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles(x86)%\nodejs\node.exe"
if not defined NODE_EXE if exist "%LocalAppData%\Programs\nodejs\node.exe" set "NODE_EXE=%LocalAppData%\Programs\nodejs\node.exe"

if not defined NODE_EXE (
  echo Node.js was not found.
  echo Install Node.js LTS from https://nodejs.org/ and run this again.
  pause
  exit /b 1
)

for %%I in ("%NODE_EXE%") do set "NODE_DIR=%%~dpI"
set "PATH=%NODE_DIR%;%PATH%"
if exist "%NODE_DIR%node_modules\npm\bin\npm-cli.js" set "NPM_CLI=%NODE_DIR%node_modules\npm\bin\npm-cli.js"

if not defined NPM_CLI (
  echo npm CLI was not found next to Node:
  echo %NODE_DIR%node_modules\npm\bin\npm-cli.js
  echo Reinstall Node.js LTS from https://nodejs.org/
  pause
  exit /b 1
)

if not exist "node_modules\next\package.json" (
  echo Installing dependencies...
  call "%NODE_EXE%" "%NPM_CLI%" install
  if errorlevel 1 (
    echo Dependency install failed.
    pause
    exit /b 1
  )
)

echo Starting Cold Tweaks 3D website at http://localhost:3000
echo Press Ctrl+C in this window to stop the server.
call "%NODE_EXE%" "%NPM_CLI%" run dev
