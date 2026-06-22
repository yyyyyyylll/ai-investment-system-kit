[CmdletBinding()]
param(
    [string]$TargetDir = "D:\投研工作台",
    [string]$Company = "NVIDIA",
    [string]$Ticker = "NVDA",
    [string]$Question = "重点看 AI 数据中心需求、竞争格局、估值风险和未来 3 个跟踪指标。",
    [switch]$SendFeishu
)

$ErrorActionPreference = "Stop"

$targetRoot = [System.IO.Path]::GetFullPath($TargetDir)
$logDir = Join-Path $targetRoot "logs"
$logPath = Join-Path $logDir "company-research-demo.log"
$researchDir = Join-Path $targetRoot "output\research"
New-Item -ItemType Directory -Force -Path $logDir, $researchDir | Out-Null

function Write-Log {
    param([string]$Message)
    $line = "$(Get-Date -Format "yyyy-MM-dd HH:mm:ss") $Message"
    Add-Content -Path $logPath -Value $line
    Write-Host $line
}

if (-not (Get-Command codex -ErrorAction SilentlyContinue)) {
    throw "Codex CLI not found. Install Codex and run codex login before this demo."
}

if (-not (Test-Path (Join-Path $targetRoot "AGENTS.md"))) {
    throw "Target workspace not installed at $targetRoot. Run install.ps1 first."
}

$date = Get-Date -Format "yyyy-MM-dd"
$safeTicker = ($Ticker -replace '[^A-Za-z0-9._-]', '').ToUpperInvariant()
if (-not $safeTicker) {
    $safeTicker = "COMPANY"
}
$reportPath = Join-Path $researchDir "$date-$safeTicker-company-research.md"

$prompt = @"
你正在为非技术背景老板做一个 AI 投研系统现场演示。

请研究公司：$Company
Ticker：$Ticker
研究问题：$Question

请直接创建或覆盖这个 Markdown 文件：
$reportPath

写作要求：
1. 用中文。
2. 不要给买卖建议，不要写“必须买/必须卖”。
3. 所有事实、数字、日期、新闻都要标来源；无法确认的标为 [待验证]。
4. 把事实、推测、待验证分开。
5. 输出结构必须包含：
   - 一句话结论
   - 业务和核心驱动
   - 供给/竞争格局
   - 需求逻辑
   - 关键变量
   - 估值/空间
   - 反方证据和风险
   - 未来 3-5 个跟踪指标
   - 待人工确认的信息
   - 可沉淀进 hypothesis/ 的投资假设草案
6. 如果需要联网，请搜索并引用来源；如果无法联网，明确写“联网检索未完成”，并给出下一步人工核验清单。
7. 完成后在最后写一段“飞书摘要”，不超过 8 条 bullet，方便复制到飞书。
"@

Write-Log "Starting company research demo for $Company ($Ticker)."
Push-Location $targetRoot
try {
    & codex exec --sandbox workspace-write $prompt 2>&1 | ForEach-Object { Write-Log $_ }
    if ($LASTEXITCODE -ne 0) {
        throw "codex exec failed with exit code $LASTEXITCODE"
    }
} finally {
    Pop-Location
}

if (-not (Test-Path $reportPath)) {
    throw "Codex completed but report was not found: $reportPath"
}

Write-Log "Report created: $reportPath"

if ($SendFeishu) {
    $summary = Get-Content $reportPath -Raw
    $idx = $summary.IndexOf("飞书摘要")
    if ($idx -ge 0) {
        $summary = $summary.Substring($idx)
    }
    if ($summary.Length -gt 1800) {
        $summary = $summary.Substring(0, 1800) + "`n...(已截断，完整报告见本地文件)"
    }
    $text = @"
公司研究演示已生成：$Company ($Ticker)

文件：$reportPath

$summary
"@
    $sender = Join-Path $PSScriptRoot "03-test-feishu-webhook.ps1"
    if (-not (Test-Path $sender)) {
        $sender = Join-Path $targetRoot "scripts\test-feishu-webhook.ps1"
    }
    & powershell -ExecutionPolicy Bypass -File $sender -TargetDir $targetRoot -Text $text
    Write-Log "Feishu research summary sent."
}

Write-Host ""
Write-Host "Company research demo report:" -ForegroundColor Green
Write-Host "  $reportPath"

