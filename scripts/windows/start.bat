@echo off
setlocal enabledelayedexpansion

REM ==============================================================
REM DayZ Web Panel - Start script (Windows 11)
REM - Ensures dist build exists
REM - Starts the Node server (serves SPA + API)
REM
REM Logs to ./data/logs/start-YYYYMMDD-HHMMSS.log
REM ==============================================================

set ROOT=%~dp0../..
cd /d "%ROOT%"

if not exist "data/logs" mkdir "data/logs"

for /f "tokens=1-4 delims=/ " %%a in ("%date%") do (
  set d1=%%a
  set d2=%%b
  set d3=%%c
)
for /f "tokens=1-3 delims=:., " %%a in ("%time%") do (
  set t1=%%a
  set t2=%%b
  set t3=%%c
)

set LOGFILE=data/logs/start-%d3%-%d2%-%d1%_%t1%-%t2%-%t3%.log

call :log "=== DayZ Web Panel Start ==="

REM --- verify build ---
if not exist "dist/server/node-build.mjs" (
  call :log "dist not found. Running build..."
  npm run build >>"%LOGFILE%" 2>&1
  if errorlevel 1 (
    call :log "ERROR: build failed. See log: %LOGFILE%"
    exit /b 21
  )
)

call :log "Starting server..."
node dist/server/node-build.mjs >>"%LOGFILE%" 2>&1

REM If node exits, we log the exit code
set EXITCODE=%errorlevel%
call :log "Server exited with code %EXITCODE%"
exit /b %EXITCODE%

:log
echo [%date% %time%] %~1
echo [%date% %time%] %~1>>"%LOGFILE%"
exit /b 0
