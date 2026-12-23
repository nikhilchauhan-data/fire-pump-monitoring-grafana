@echo off
rem ==========================================================================
rem  Start Node-RED on Windows.
rem
rem  1) Install Node.js (LTS) once, then in cmd:  npm install -g --unsafe-perm node-red
rem  2) Copy this file to  start-local.bat  (same folder) and edit the values below.
rem     start-local.bat is ignored by git, so your passwords never go to GitHub.
rem  3) Double-click start-local.bat, then open http://localhost:1880
rem
rem  First start: it installs the needed nodes and loads the flows into  local-data\
rem  Later starts: your changes made in the editor are kept in  local-data\flows.json
rem ==========================================================================

rem --- database (your local PostgreSQL). You may also use your own user here.
set PG_HOST=127.0.0.1
set PG_PORT=5433
set PG_DATABASE=fire_pump_db
set PG_USER=nodered_writer
set PG_PASSWORD=change_me

rem --- e-mails (SEND_MAIL=false means: only preview at http://localhost:1880/firepump/preview)
set SITE_NAME=Fire Pump Station
set CLIENT_NAME=Sir / Madam
set COMPANY_NAME=XYZ COMPANY
set MAIL_TO=alerts@example.com
set SEND_MAIL=false
set SMTP_HOST=smtp.example.com

rem --- alert behaviour
set REMIND_MIN=0
set CONFIRM_SAMPLES=2
set STALE_SEC=120

rem --- key that encrypts the saved SMTP user id / password
set NODE_RED_CREDENTIAL_SECRET=change_me

rem --- the daily report runs at 08:05 in the time zone of this computer

set DATA=%~dp0local-data
if not exist "%DATA%" mkdir "%DATA%"
if not exist "%DATA%\package.json" copy "%~dp0package.json" "%DATA%\package.json" >nul
if not exist "%DATA%\node_modules" (
  pushd "%DATA%"
  call npm install --omit=dev --no-update-notifier --no-fund
  popd
)
if not exist "%DATA%\flows.json" copy "%~dp0flows.json" "%DATA%\flows.json" >nul
copy /y "%~dp0settings.js" "%DATA%\settings.js" >nul

call node-red -u "%DATA%"
pause
