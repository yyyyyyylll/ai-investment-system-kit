[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台"
)

$ErrorActionPreference = "Continue"
$failures = 0

function Check {
    param(
        [string]$Name,
        [scriptblock]$Test,
        [string]$Fix = ""
    )
    $ok = $false
    try {
        $ok = [bool](& $Test)
    } catch {
        $ok = $false
    }
    if ($ok) {
        Write-Host "[OK] $Name" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $Name" -ForegroundColor Red
        if ($Fix) {
            Write-Host "      $Fix" -ForegroundColor Yellow
        }
        $script:failures += 1
    }
}

Write-Host "=== AI Investment System healthcheck ===" -ForegroundColor Cyan
Write-Host "TargetDir: $TargetDir"

Check "Target directory exists" { Test-Path $TargetDir } "Run 01-install.ps1."
Check "AGENTS.md exists" { Test-Path (Join-Path $TargetDir "AGENTS.md") } "Starter workspace was not copied."
Check "wiki exists" { Test-Path (Join-Path $TargetDir "wiki") } "Starter workspace was not copied."
Check "built-in daily-watch exists" { Test-Path (Join-Path $TargetDir "tools\daily-watch\scripts\check_setup.py") } "Starter workspace was not copied correctly."
Check "daily-watch config exists" { Test-Path (Join-Path $TargetDir "config\daily-watchlist.yaml") } "Run 01-install.ps1."
Check "watchlist exists" { Test-Path (Join-Path $TargetDir "config\daily-watchlist-watchlist.md") } "Run 01-install.ps1."
Check "feishu.env exists" { Test-Path (Join-Path $TargetDir "config\feishu.env") } "Copy examples/feishu.env.example and fill values."
Check "Python available" { [bool](Get-Command python -ErrorAction SilentlyContinue) } "Install Python 3.10+."
Check "Git available" { [bool](Get-Command git -ErrorAction SilentlyContinue) } "Install Git for Windows."
Check "Codex available" { [bool](Get-Command codex -ErrorAction SilentlyContinue) } "Install Codex CLI and run codex login."

$dw = Join-Path $TargetDir "tools\daily-watch"
if (Test-Path $dw) {
    Push-Location $TargetDir
    try {
        Write-Host "[INFO] Running built-in daily-watch check_setup.py"
        & python tools\daily-watch\scripts\check_setup.py
        if ($LASTEXITCODE -ne 0) {
            $failures += 1
        }
    } finally {
        Pop-Location
    }
}

Write-Host ""
if ($failures -eq 0) {
    Write-Host "Healthcheck passed." -ForegroundColor Green
    exit 0
}

Write-Host "Healthcheck found $failures issue(s)." -ForegroundColor Red
exit 1
