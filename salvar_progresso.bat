@echo off
chcp 65001 >nul
cd /d "%~dp0"

if "%1"=="/silent" goto silent

echo ===================================================
echo   SALVANDO PROGRESSO E ENVIANDO PARA O GITHUB...
echo ===================================================
echo.
git add -A
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "Progresso sincronizado em %date% %time%"
) else (
    echo Nenhuma alteracao local nova para commitar.
)
git pull --rebase --autostash origin main
git push origin main
echo.
echo ===================================================
echo   PROCESSO CONCLUIDO! Pressione qualquer tecla...
echo ===================================================
pause
goto end

:silent
set LOGFILE=%~dp0sync_git.log
echo [%date% %time%] Iniciando sincronizacao automatica (a cada 3h)... >> "%LOGFILE%"
git add -A >> "%LOGFILE%" 2>&1
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "Sincronizacao automatica - %date% %time%" >> "%LOGFILE%" 2>&1
) else (
    echo [%date% %time%] Sem alteracoes locais novas. Verificando push/pull... >> "%LOGFILE%"
)
git pull --rebase --autostash origin main >> "%LOGFILE%" 2>&1
git push origin main >> "%LOGFILE%" 2>&1
if errorlevel 1 (
    echo [%date% %time%] ERRO ao sincronizar com GitHub. >> "%LOGFILE%"
) else (
    echo [%date% %time%] SUCESSO: Sincronizado com GitHub (origin/main). >> "%LOGFILE%"
)

:end
