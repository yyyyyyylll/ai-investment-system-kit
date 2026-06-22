[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台",
    [string]$TaskName = "AIInvestmentDailyReport",
    [string]$Time = "07:30"
)

$ErrorActionPreference = "Stop"

$targetRoot = [System.IO.Path]::GetFullPath($TargetDir)
$runtimeScript = Join-Path $targetRoot "scripts\run-daily-report.ps1"
if (-not (Test-Path $runtimeScript)) {
    throw "Runtime script not found: $runtimeScript. Run 01-install.ps1 first."
}

$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$runtimeScript`" -TargetDir `"$targetRoot`" -SendFeishu"
$trigger = New-ScheduledTaskTrigger -Daily -At $Time
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Description "Generate AI investment daily report and push to Feishu" -Force | Out-Null

Write-Host "Registered scheduled task: $TaskName at $Time" -ForegroundColor Green
Write-Host "Test manually:"
Write-Host "  Start-ScheduledTask -TaskName $TaskName"

