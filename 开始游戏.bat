@echo off
setlocal
cd /d "%~dp0"
set HORIZON_HOME=%~dp0home
set WGPU_BACKEND=gl
set PATH=%~dp0;%PATH%
start "" "%~dp0horizon-client.exe" --player-dir "%~dp0home" --resources "%~dp0resources" --render-distance 2 %*
