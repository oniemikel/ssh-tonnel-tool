@echo off
setlocal enabledelayedexpansion
title SSH Tunnel Tool

echo ========================================
echo   SSH Tunnel Tool (Updated)
echo ========================================

set /p REMOTE_IP="SSH Server IP: "
set /p SSH_USER="User Name (Default opc): "
if "%SSH_USER%"=="" set SSH_USER=opc

set /p SSH_PORT="SSH Port (Default 22): "
if "%SSH_PORT%"=="" set SSH_PORT=22

set /p KEY_FILE="Key File Path: "
set /p LOCAL_PORT="Local Port: "

set /p TARGET_INPUT="Target (Default localhost:PORT): "
if "%TARGET_INPUT%"=="" (
    set REMOTE_TARGET=localhost:%LOCAL_PORT%
) else (
    echo %TARGET_INPUT% | find ":" >nul
    if errorlevel 1 (
        set REMOTE_TARGET=localhost:%TARGET_INPUT%
    ) else (
        set REMOTE_TARGET=%TARGET_INPUT%
    )
)

:: 接続コマンド組み立て
set SSH_CMD=ssh -N -L %LOCAL_PORT%:%REMOTE_TARGET% -p %SSH_PORT%
if not "%KEY_FILE%"=="" set SSH_CMD=%SSH_CMD% -i %KEY_FILE%
set SSH_CMD=%SSH_CMD% %SSH_USER%@%REMOTE_IP%

echo.
echo Starting: %SSH_USER%@%REMOTE_IP% for localhost:%LOCAL_PORT%
start /min "SSH_TUNNEL_PROC" %SSH_CMD%

echo ----------------------------------------
echo Press any key to CLOSE the tunnel.
pause > nul

taskkill /fi "windowtitle eq SSH_TUNNEL_PROC*" /f > nul 2>&1
echo Tunnel closed.
pause