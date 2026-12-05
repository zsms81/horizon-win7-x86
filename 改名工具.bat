@echo off
setlocal
chcp 65001 >nul
rem Horizon player-name tool (32-bit Windows 7)
set "HERE=%~dp0"
if "%HERE:~-1%"=="\" set "HERE=%HERE:~0,-1%"
set "PF=%HERE%\home\horizon-player.txt"

if not exist "%HERE%\horizon-client.exe" (
  echo [ERROR] horizon-client.exe not found. Put this bat in the game folder.
  pause & exit /b 1
)

set "CUR=%USERNAME%"
if exist "%PF%" (
  for /f "tokens=2 delims=:" %%A in ('type "%PF%"') do set "CUR=%%A"
)
echo ============================================================
echo   current player name: %CUR%
echo ============================================================
set /p NAME=Enter new player name (3-16 letters, numbers, underscore):

if "%NAME%"=="" (
  echo [ERROR] empty name.
  pause & exit /b 1
)
if not exist "%HERE%\home" mkdir "%HERE%\home"
echo name:%NAME% > "%PF%"
echo.
echo Saved: name:%NAME%
echo File  : %PF%
echo It takes effect the next time you start the game.
pause