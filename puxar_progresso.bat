@echo off
chcp 65001 >nul
cd /d "%~dp0"

if "%1"=="/silent" goto silent

echo ===================================================
echo   ATUALIZANDO ARQUIVOS E TAREFAS DO GITHUB...
echo ===================================================
echo.
git pull --rebase --autostash origin main
echo.
echo ===================================================
echo   PROCESSO CONCLUIDO! Pressione qualquer tecla...
echo ===================================================
pause
goto end

:silent
set LOGFILE=%~dp0sync_git.log
echo [%date% %time%] Puxando atualizacoes no logon... >> "%LOGFILE%"
git pull --rebase --autostash origin main >> "%LOGFILE%" 2>&1

:end
