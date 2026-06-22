[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台"
)

$ErrorActionPreference = "Stop"
$targetRoot = [System.IO.Path]::GetFullPath($TargetDir)

$files = @(
    (Join-Path $targetRoot "config\daily-watchlist.env"),
    (Join-Path $targetRoot "config\daily-watchlist.yaml"),
    (Join-Path $targetRoot "config\daily-watchlist-watchlist.md"),
    (Join-Path $targetRoot "config\feishu.env")
)

foreach ($file in $files) {
    if (-not (Test-Path $file)) {
        Write-Host "[MISSING] $file" -ForegroundColor Yellow
        continue
    }
    Write-Host "[OPEN] $file" -ForegroundColor Cyan
    Start-Process notepad.exe $file
}

Write-Host ""
Write-Host "Fill these values before running healthcheck/report:"
Write-Host "  - FMP_API_KEY in daily-watchlist.env"
Write-Host "  - TUSHARE_TOKEN if using A/H shares"
Write-Host "  - watchlist rows in daily-watchlist-watchlist.md"
Write-Host "  - FEISHU_WEBHOOK_URL and FEISHU_WEBHOOK_SECRET in feishu.env"
