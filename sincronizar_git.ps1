param(
    [ValidateSet("push", "pull")]
    [string]$Mode = "push",
    [switch]$Silent
)

$ErrorActionPreference = "Continue"
$RepoDir = $PSScriptRoot
if (-not $RepoDir) { $RepoDir = (Get-Location).Path }
Set-Location -LiteralPath $RepoDir

$LogFile = Join-Path $RepoDir "sync_git.log"

function Write-SyncLog {
    param([string]$Message)
    $stamp = Get-Date -Format "dd/MM/yyyy HH:mm:ss"
    $line = "[$stamp] $Message"
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    if (-not $Silent) { Write-Host $line }
}

# Mantem o log leve (ultimas 300 linhas)
if ((Test-Path $LogFile) -and ((Get-Item $LogFile).Length -gt 200KB)) {
    $tail = Get-Content -Path $LogFile -Tail 200
    Set-Content -Path $LogFile -Value $tail -Encoding UTF8
}

# Garante OpenSSL local (evita erro schannel SEC_E_UNTRUSTED_ROOT no Windows)
git config --local http.sslBackend openssl | Out-Null

if ($Mode -eq "pull") {
    Write-SyncLog "Puxando atualizacoes do GitHub (origin/main)..."
    $out = git pull --rebase --autostash origin main 2>&1 | Out-String
    if ($out.Trim()) { Write-SyncLog $out.Trim() }
    if ($LASTEXITCODE -eq 0) {
        Write-SyncLog "SUCESSO: Repositorio atualizado com origin/main."
        exit 0
    } else {
        Write-SyncLog "ERRO ao puxar atualizacoes (ExitCode $LASTEXITCODE)."
        exit $LASTEXITCODE
    }
}

Write-SyncLog "Iniciando sincronizacao automatica (a cada 3h)..."

git add -A 2>&1 | Out-Null
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    $msg = "Sincronizacao automatica - $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')"
    $commitOut = git commit -m $msg 2>&1 | Out-String
    if ($commitOut.Trim()) { Write-SyncLog $commitOut.Trim() }
} else {
    Write-SyncLog "Sem alteracoes locais novas para commitar. Verificando pull/push..."
}

$pullOut = git pull --rebase --autostash origin main 2>&1 | Out-String
if ($pullOut.Trim()) { Write-SyncLog $pullOut.Trim() }
if ($LASTEXITCODE -ne 0) {
    Write-SyncLog "ERRO no git pull --rebase (ExitCode $LASTEXITCODE). Abortando rebase se necessario."
    git rebase --abort 2>$null | Out-Null
    exit 1
}

$pushOut = git push origin main 2>&1 | Out-String
if ($pushOut.Trim()) { Write-SyncLog $pushOut.Trim() }
if ($LASTEXITCODE -ne 0) {
    Write-SyncLog "ERRO no git push origin main (ExitCode $LASTEXITCODE)."
    exit 1
}

Write-SyncLog "SUCESSO: Alteracoes sincronizadas com GitHub (origin/main)."
exit 0
