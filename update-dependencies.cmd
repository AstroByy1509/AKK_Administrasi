@echo off
cd /d "%~dp0"
call npm install --package-lock-only --ignore-scripts --no-audit
if errorlevel 1 exit /b 1
call npm ci
if errorlevel 1 exit /b 1
call npm ls mysql2 ws undici dompurify --all
if errorlevel 1 exit /b 1
call npm audit
