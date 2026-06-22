[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台",
    [string]$WebhookUrl = "",
    [string]$Secret = "",
    [string]$Text = "AI 投研系统飞书测试"
)

$ErrorActionPreference = "Stop"

function Read-EnvFile {
    param([string]$Path)
    $map = @{}
    if (-not (Test-Path $Path)) {
        return $map
    }
    Get-Content $Path | ForEach-Object {
        $line = $_.Trim()
        if (-not $line -or $line.StartsWith("#")) {
            return
        }
        $idx = $line.IndexOf("=")
        if ($idx -gt 0) {
            $key = $line.Substring(0, $idx).Trim()
            $value = $line.Substring($idx + 1).Trim()
            $map[$key] = $value
        }
    }
    return $map
}

function New-FeishuSignature {
    param(
        [string]$Timestamp,
        [string]$Secret
    )
    $stringToSign = "$Timestamp`n$Secret"
    $encoding = [System.Text.Encoding]::UTF8
    $hmac = New-Object System.Security.Cryptography.HMACSHA256
    $hmac.Key = $encoding.GetBytes($stringToSign)
    return [Convert]::ToBase64String($hmac.ComputeHash($encoding.GetBytes("")))
}

$envPath = Join-Path $TargetDir "config\feishu.env"
$env = Read-EnvFile -Path $envPath
if (-not $WebhookUrl -and $env.ContainsKey("FEISHU_WEBHOOK_URL")) {
    $WebhookUrl = $env["FEISHU_WEBHOOK_URL"]
}
if (-not $Secret -and $env.ContainsKey("FEISHU_WEBHOOK_SECRET")) {
    $Secret = $env["FEISHU_WEBHOOK_SECRET"]
}

if (-not $WebhookUrl -or $WebhookUrl -like "*replace-me*") {
    throw "Missing FEISHU_WEBHOOK_URL. Fill $envPath or pass -WebhookUrl."
}

$payload = @{
    msg_type = "text"
    content = @{
        text = $Text
    }
}

if ($Secret -and $Secret -notlike "*replace-me*") {
    $timestamp = [string][int][double]::Parse((Get-Date -UFormat %s))
    $payload["timestamp"] = $timestamp
    $payload["sign"] = New-FeishuSignature -Timestamp $timestamp -Secret $Secret
}

$json = $payload | ConvertTo-Json -Depth 10
$response = Invoke-RestMethod -Uri $WebhookUrl -Method Post -ContentType "application/json; charset=utf-8" -Body $json
$response | ConvertTo-Json -Depth 10

