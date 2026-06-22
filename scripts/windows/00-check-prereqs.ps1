[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台"
)

$ErrorActionPreference = "Continue"

function Test-CommandAvailable {
    param([string]$Name)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    return [bool]$cmd
}

function Write-Check {
    param(
        [string]$Name,
        [bool]$Ok,
        [string]$Detail = ""
    )
    if ($Ok) {
        Write-Host "[OK] $Name $Detail" -ForegroundColor Green
    } else {
        Write-Host "[MISSING] $Name $Detail" -ForegroundColor Red
    }
}

Write-Host "=== AI Investment System prereq check ===" -ForegroundColor Cyan
Write-Host "TargetDir: $TargetDir"

$gitOk = Test-CommandAvailable "git"
Write-Check "Git" $gitOk $(if ($gitOk) { (& git --version) -join " " } else { "Install: winget install Git.Git" })

$pythonOk = Test-CommandAvailable "python"
$pythonDetail = ""
if ($pythonOk) {
    $pythonDetail = ((& python --version 2>&1) -join " ")
}
Write-Check "Python" $pythonOk $(if ($pythonOk) { $pythonDetail } else { "Install: winget install Python.Python.3.11" })

$codexOk = Test-CommandAvailable "codex"
$codexDetail = ""
if ($codexOk) {
    $codexDetail = ((& codex --version 2>&1) -join " ")
}
Write-Check "Codex CLI" $codexOk $(if ($codexOk) { $codexDetail } else { "Install and run codex login before automation." })

$wingetOk = Test-CommandAvailable "winget"
Write-Check "winget" $wingetOk $(if ($wingetOk) { ((& winget --version 2>&1) -join " ") } else { "Windows App Installer may be missing." })

$drive = Split-Path -Qualifier $TargetDir
$driveOk = Test-Path $drive
Write-Check "Target drive $drive" $driveOk

$policy = Get-ExecutionPolicy -Scope CurrentUser
Write-Host "[INFO] PowerShell CurrentUser ExecutionPolicy: $policy"
if ($policy -eq "Restricted") {
    Write-Host "[ACTION] Run: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Next:"
Write-Host "  .\scripts\windows\01-install.ps1 -TargetDir `"$TargetDir`""

