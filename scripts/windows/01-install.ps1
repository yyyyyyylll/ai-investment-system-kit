[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台",
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Resolve-RepoRoot {
    return (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
}

function Copy-DirectoryContents {
    param(
        [string]$Source,
        [string]$Destination
    )
    if (-not (Test-Path $Source)) {
        throw "Source not found: $Source"
    }
    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    Get-ChildItem -LiteralPath $Source -Force | ForEach-Object {
        $dest = Join-Path $Destination $_.Name
        if ($_.PSIsContainer) {
            Copy-Item -LiteralPath $_.FullName -Destination $dest -Recurse -Force
        } else {
            Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
        }
    }
}

$repoRoot = Resolve-RepoRoot
$targetRoot = [System.IO.Path]::GetFullPath($TargetDir)

Write-Host "=== AI Investment System installer ===" -ForegroundColor Cyan
Write-Host "Repo:   $repoRoot"
Write-Host "Target: $targetRoot"

if ((Test-Path $targetRoot) -and -not $Force) {
    Write-Host "Target exists. Existing files may be updated, but config files are not intentionally deleted." -ForegroundColor Yellow
}
New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null

Write-Host "[1/6] Copy starter workspace"
Copy-DirectoryContents -Source (Join-Path $repoRoot "starter-workspace") -Destination $targetRoot

Write-Host "[2/6] Create local runtime directories"
$dirs = @(
    "config",
    "logs",
    "scripts",
    "daily-watchlist-reports",
    "docs\handoff",
    "output\daily",
    "output\research",
    "output\weekly",
    "hypothesis",
    "wiki\sources",
    "wiki\raw",
    "wiki\entities",
    "wiki\concepts",
    "wiki\explorations"
)
foreach ($dir in $dirs) {
    New-Item -ItemType Directory -Force -Path (Join-Path $targetRoot $dir) | Out-Null
}

Write-Host "[3/6] Copy handoff templates"
Copy-DirectoryContents -Source (Join-Path $repoRoot "templates") -Destination (Join-Path $targetRoot "docs\handoff")

Write-Host "[4/6] Copy runtime scripts"
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\windows\03-test-feishu-webhook.ps1") -Destination (Join-Path $targetRoot "scripts\test-feishu-webhook.ps1") -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\windows\02-open-configs.ps1") -Destination (Join-Path $targetRoot "scripts\open-configs.ps1") -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\windows\04-healthcheck.ps1") -Destination (Join-Path $targetRoot "scripts\healthcheck.ps1") -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\windows\05-run-daily-report.ps1") -Destination (Join-Path $targetRoot "scripts\run-daily-report.ps1") -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\windows\06-register-daily-task.ps1") -Destination (Join-Path $targetRoot "scripts\register-daily-task.ps1") -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\windows\07-company-research-demo.ps1") -Destination (Join-Path $targetRoot "scripts\company-research-demo.ps1") -Force

$feishuEnv = Join-Path $targetRoot "config\feishu.env"
if (-not (Test-Path $feishuEnv)) {
    Copy-Item -LiteralPath (Join-Path $repoRoot "examples\feishu.env.example") -Destination $feishuEnv -Force
}

Write-Host "[5/6] Prepare built-in daily-watch configs"
$dailyConfigExamples = Join-Path $targetRoot "tools\daily-watch\config-examples"
if (-not (Test-Path $dailyConfigExamples)) {
    throw "Built-in daily-watch examples not found: $dailyConfigExamples"
}

$configCopies = @(
    @{ Source = "daily-watchlist.env.example"; Destination = "daily-watchlist.env" },
    @{ Source = "daily-watchlist.example.yaml"; Destination = "daily-watchlist.yaml" },
    @{ Source = "daily-watchlist.watchlist.example.md"; Destination = "daily-watchlist-watchlist.md" },
    @{ Source = "hypothesis-tracker.example.yaml"; Destination = "hypothesis-tracker.yaml" },
    @{ Source = "hypothesis-tracker.rules.example.md"; Destination = "hypothesis-tracker.rules.md" }
)

foreach ($copy in $configCopies) {
    $source = Join-Path $dailyConfigExamples $copy.Source
    $destination = Join-Path $targetRoot ("config\" + $copy.Destination)
    if ((-not (Test-Path $destination)) -or $Force) {
        Copy-Item -LiteralPath $source -Destination $destination -Force
    }
}

Write-Host "[6/6] Write install summary"
$summary = @"
# Install Summary

Installed at: $targetRoot
Installed on: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## Next manual steps

1. Fill market data API keys:
   $targetRoot\config\daily-watchlist.env

2. Fill watchlist:
   $targetRoot\config\daily-watchlist-watchlist.md

3. Fill Feishu webhook:
   $targetRoot\config\feishu.env

4. Run healthcheck:
   .\scripts\windows\04-healthcheck.ps1 -TargetDir "$targetRoot"

5. Open config files:
   .\scripts\windows\02-open-configs.ps1 -TargetDir "$targetRoot"

6. Test Feishu:
   .\scripts\windows\03-test-feishu-webhook.ps1 -TargetDir "$targetRoot" -Text "AI 投研系统飞书测试"

7. Run daily report:
   .\scripts\windows\05-run-daily-report.ps1 -TargetDir "$targetRoot" -SendFeishu

8. Run company research demo:
   .\scripts\windows\07-company-research-demo.ps1 -TargetDir "$targetRoot" -Company "NVIDIA" -Ticker "NVDA" -SendFeishu

"@
Set-Content -Path (Join-Path $targetRoot "INSTALL-SUMMARY.md") -Value $summary -Encoding UTF8

Write-Host ""
Write-Host "Installed. Read: $targetRoot\INSTALL-SUMMARY.md" -ForegroundColor Green
