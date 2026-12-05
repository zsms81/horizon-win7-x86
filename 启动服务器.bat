@echo off
setlocal EnableDelayedExpansion
rem Horizon One-Click Server (works on 32-bit Windows 7)
set "HERE=%~dp0"
if "%HERE:~-1%"=="\" set "HERE=%HERE:~0,-1%"

set "PORT=25565"
set "MAXPLAYERS=8"
set "MOTD=Horizon 32-bit Server"
set "VIEW=4"
set "SIM=4"
set "GAMEMODE=survival"
set "DIFFICULTY=normal"
set "ONLINE=0"

if not exist "%HERE%\horizon-client.exe" (
  echo [ERROR] horizon-client.exe not found. Put this bat in the game folder.
  pause & exit /b 1
)
if not exist "%HERE%\resources\horizon-resources.json" (
  echo [ERROR] resources folder not found. Put this bat in the game folder.
  pause & exit /b 1
)

set "SRV=%HERE%\server"
if not exist "%SRV%" mkdir "%SRV%"

if not exist "%SRV%\server.properties" (
  > "%SRV%\server.properties" echo #Minecraft server properties
  >> "%SRV%\server.properties" echo online-mode=%ONLINE%
  >> "%SRV%\server.properties" echo level-name=world
  >> "%SRV%\server.properties" echo server-port=%PORT%
  >> "%SRV%\server.properties" echo motd=%MOTD%
  >> "%SRV%\server.properties" echo max-players=%MAXPLAYERS%
  >> "%SRV%\server.properties" echo view-distance=%VIEW%
  >> "%SRV%\server.properties" echo simulation-distance=%SIM%
  >> "%SRV%\server.properties" echo gamemode=%GAMEMODE%
  >> "%SRV%\server.properties" echo difficulty=%DIFFICULTY%
  >> "%SRV%\server.properties" echo white-list=false
  >> "%SRV%\server.properties" echo enforce-whitelist=false
  >> "%SRV%\server.properties" echo spawn-protection=0
  >> "%SRV%\server.properties" echo pause-when-empty-seconds=60
  echo [first run] wrote %SRV%\server.properties
) else (
  echo [keep] using existing %SRV%\server.properties
)

if not exist "%SRV%\eula.txt" (
  > "%SRV%\eula.txt" echo #EULA true = accept Mojang's EULA
  >> "%SRV%\eula.txt" echo eula=true
  echo [first run] wrote %SRV%\eula.txt
)

echo.
echo ============================================================
echo   Horizon server starting...
echo   port     : %PORT%
echo   world    : %SRV%\world
echo   config   : %SRV%\server.properties
echo ============================================================
echo   join from this PC   : 127.0.0.1:%PORT%
echo   join from LAN       : run ipconfig, give others your-IP:%PORT%
echo   stop                : close this window or type stop
echo.
cd /d "%SRV%"
"%HERE%\horizon-client.exe" --resources "%HERE%\resources" --dedicated --nogui --port %PORT% --universe "."
pause