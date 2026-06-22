[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台",
    [switch]$SendFeishu
)

$ErrorActionPreference = "Stop"

$targetRoot = [System.IO.Path]::GetFullPath($TargetDir)
$dailyRoot = Join-Path $targetRoot "tools\daily-watch"
$logDir = Join-Path $targetRoot "logs"
$logPath = Join-Path $logDir "daily-report.log"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

function Write-Log {
    param([string]$Message)
    $line = "$(Get-Date -Format "yyyy-MM-dd HH:mm:ss") $Message"
    Add-Content -Path $logPath -Value $line
    Write-Host $line
}

if (-not (Test-Path (Join-Path $dailyRoot "scripts\generate_daily_report.py"))) {
    throw "built-in daily-watch not found at $dailyRoot"
}

Write-Log "Starting daily report."
Push-Location $targetRoot
try {
    & python tools\daily-watch\scripts\generate_daily_report.py 2>&1 | ForEach-Object { Write-Log $_ }
    if ($LASTEXITCODE -ne 0) {
        throw "generate_daily_report.py failed with exit code $LASTEXITCODE"
    }
} finally {
    Pop-Location
}

$reportsRoot = Join-Path $targetRoot "daily-watchlist-reports"
$latest = Get-ChildItem -Path $reportsRoot -Filter "*.md" -Recurse -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $latest) {
    throw "No report file found under $reportsRoot"
}

Write-Log "Latest report: $($latest.FullName)"

if ($SendFeishu) {
    $text = @"
AI 投研日报已生成

时间：$(Get-Date -Format "yyyy-MM-dd HH:mm")
文件：$($latest.FullName)

请打开 Windows 工作台查看完整日报。涉及投资决策的信息需人工复核来源。
"@
    $sender = Join-Path $PSScriptRoot "03-test-feishu-webhook.ps1"
    if (-not (Test-Path $sender)) {
        $sender = Join-Path $targetRoot "scripts\test-feishu-webhook.ps1"
    }
    & powershell -ExecutionPolicy Bypass -File $sender -TargetDir $targetRoot -Text $text
    Write-Log "Feishu notification sent."
}

Write-Log "Daily report completed."
