$ErrorActionPreference = "Stop"

$ScriptDir = $PSScriptRoot
if (-not $ScriptDir) {
    $ScriptDir = (Get-Location).Path
}

$SalvarPath = Join-Path $ScriptDir "salvar_progresso.bat"
$PuxarPath = Join-Path $ScriptDir "puxar_progresso.bat"
$HiddenRunner = Join-Path $ScriptDir "executar_oculto.vbs"

Write-Host "Configurando agendamentos automaticos no Windows..." -ForegroundColor Cyan

# Cria wrapper VBS para executar .bat sem piscar janela preta na tela
$VbsContent = @"
Set WshShell = CreateObject("WScript.Shell")
If WScript.Arguments.Count > 0 Then
    WshShell.Run """" & WScript.Arguments(0) & """ /silent", 0, False
End If
"@
Set-Content -Path $HiddenRunner -Value $VbsContent -Encoding ASCII

# 1. Configura o Puxar no Logon via Pasta de Inicializacao do Windows (nao exige Admin)
$StartupDir = [System.IO.Path]::Combine($env:APPDATA, "Microsoft\Windows\Start Menu\Programs\Startup")
$StartupBat = [System.IO.Path]::Combine($StartupDir, "Valteir_Imoveis_Puxar.bat")
$StartupContent = "@echo off`r`nwscript.exe `"$HiddenRunner`" `"$PuxarPath`""

Set-Content -Path $StartupBat -Value $StartupContent -Encoding ASCII
Write-Host "SUCESSO: Puxar automatico no logon configurado." -ForegroundColor Green

# 2. Remove tarefa diaria antiga (18:00) se existir
schtasks /delete /tn "Valteir_Imoveis_Salvar_Diario" /f 2>$null | Out-Null

# 3. Cria a nova tarefa de Push Automatico a cada 3 horas (execucao silenciosa)
$TaskName = "Valteir_Imoveis_Push_3h"
$Action = New-ScheduledTaskAction -Execute "wscript.exe" -Argument "`"$HiddenRunner`" `"$SalvarPath`"" -WorkingDirectory $ScriptDir
$Trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).Date -RepetitionInterval (New-TimeSpan -Hours 3) -RepetitionDuration (New-TimeSpan -Days 9999)
$Settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 15) `
    -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Settings $Settings -Description "Sincroniza e faz git push automatico do repositorio Valteir PROJETOS a cada 3 horas." -Force | Out-Null

Write-Host "SUCESSO: Tarefa '$TaskName' configurada para rodar a cada 3 horas (silenciosamente)." -ForegroundColor Green
Write-Host "1. Ao iniciar a sessao (logon) -> puxar alteracoes do GitHub" -ForegroundColor White
Write-Host "2. A cada 3 horas -> commit + pull --rebase + push automatico para o GitHub" -ForegroundColor White
