@echo off
cd /d "%~dp0"
if "%1"=="/silent" (
    powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0sincronizar_git.ps1" -Mode push -Silent
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sincronizar_git.ps1" -Mode push
    pause
)
