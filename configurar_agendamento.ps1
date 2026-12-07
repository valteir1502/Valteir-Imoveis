$ErrorActionPreference = "Stop"

$ScriptDir = $PSScriptRoot
if (-not $ScriptDir) {
    $ScriptDir = (Get-Location).Path
}

$SyncPs1 = Join-Path $ScriptDir "sincronizar_git.ps1"
$HiddenRunner = Join-Path $ScriptDir "executar_oculto.vbs"

Write-Host "Configurando agendamentos automaticos no Windows..." -ForegroundColor Cyan

# Wrapper VBS para executar PowerShell totalmente oculto (zero janela piscando)
$VbsContent = @"
Set WshShell = CreateObject("WScript.Shell")
If WScript.Arguments.Count >= 2 Then
    WshShell.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & WScript.Arguments(0) & """ -Mode " & WScript.Arguments(1) & " -Silent", 0, False
End If
"@
Set-Content -Path $HiddenRunner -Value $VbsContent -Encoding ASCII

# 1. Configura o Puxar no Logon via Pasta de Inicializacao do Windows
$StartupDir = [System.IO.Path]::Combine($env:APPDATA, "Microsoft\Windows\Start Menu\Programs\Startup")
$StartupBat = [System.IO.Path]::Combine($StartupDir, "Valteir_Imoveis_Puxar.bat")
$StartupContent = "@echo off`r`nwscript.exe `"$HiddenRunner`" `"$SyncPs1`" pull"
Set-Content -Path $StartupBat -Value $StartupContent -Encoding ASCII
Write-Host "SUCESSO: Puxar automatico no logon configurado." -ForegroundColor Green

# 2. Remove tarefa diaria antiga se existir
Unregister-ScheduledTask -TaskName "Valteir_Imoveis_Salvar_Diario" -Confirm:$false -ErrorAction SilentlyContinue

# 3. Cria tarefa de Push Automatico a cada 3 horas (silenciosa)
$TaskName = "Valteir_Imoveis_Push_3h"
$Action = New-ScheduledTaskAction -Execute "wscript.exe" -Argument "`"$HiddenRunner`" `"$SyncPs1`" push" -WorkingDirectory $ScriptDir
$Trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).Date -RepetitionInterval (New-TimeSpan -Hours 3) -RepetitionDuration (New-TimeSpan -Days 9999)
$Settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 15) `
    -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Settings $Settings -Description "Sincroniza e faz git push automatico do repositorio Valteir PROJETOS a cada 3 horas." -Force | Out-Null

Write-Host "SUCESSO: Tarefa '$TaskName' configurada para rodar a cada 3 horas (silenciosamente)." -ForegroundColor Green
