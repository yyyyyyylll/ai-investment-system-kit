[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台",
    [switch]$SkipDailyWatchlist,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "scripts\windows\01-install.ps1") -TargetDir $TargetDir -SkipDailyWatchlist:$SkipDailyWatchlist -Force:$Force

