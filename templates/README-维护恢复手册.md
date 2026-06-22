# 维护恢复手册

目标：老板电脑重启、Windows 更新、飞书推送失败或日报失败时，按这份手册恢复。

## 关键路径

```text
D:\投研工作台
D:\投研工作台\tools\daily-watch
D:\投研工作台\daily-watchlist-reports
D:\投研工作台\config\feishu.env
D:\投研工作台\logs
D:\投研工作台\scripts
```

## 常用检查

```powershell
cd <安装包仓库目录>
.\scripts\windows\04-healthcheck.ps1 -TargetDir "D:\投研工作台"
```

## 测试飞书

```powershell
.\scripts\windows\03-test-feishu-webhook.ps1 -TargetDir "D:\投研工作台" -Text "飞书恢复测试"
```

## 手动跑日报

```powershell
.\scripts\windows\05-run-daily-report.ps1 -TargetDir "D:\投研工作台" -SendFeishu
```

## 常见问题

### 飞书收不到

1. 检查 `D:\投研工作台\config\feishu.env`。
2. 确认 webhook 没换。
3. 确认 secret 没多空格。
4. 运行飞书测试脚本。

### 日报失败

1. 检查 `D:\投研工作台\logs\daily-report.log`。
2. 检查 `D:\投研工作台\config\daily-watchlist.env` 是否填了 `FMP_API_KEY`。
3. 在 `D:\投研工作台` 运行：

```powershell
python tools\daily-watch\scripts\check_setup.py
```

### 定时任务不跑

1. 打开 Windows Task Scheduler。
2. 查找任务 `AIInvestmentDailyReport`。
3. 右键手动运行。
4. 看 `D:\投研工作台\logs\daily-report.log`。
