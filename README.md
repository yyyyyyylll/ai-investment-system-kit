# AI 投研系统三小时交付包

这个仓库用于把 AI 投研系统快速安装到一台 Windows 电脑上。目标不是现场从零研究所有项目，而是把已经封装好的工作台骨架、公司研究演示、日报模块、飞书推送和恢复手册复制到目标机器，并在 3 小时内跑通验收。

## 首发展示顺序

第一效果：研究一家公司。  
老板现场给一个公司或 ticker，系统生成一份结构化深挖报告，并可把摘要推送到飞书。

第二效果：把研究结论沉淀成假设。  
报告最后会给出可写入 `hypothesis/` 的假设草案。

第三效果：飞书推送研究摘要。  
先保证老板手机能看到结果，再谈自动日报和双向对话。

第四效果：日报作为后续自动化能力。  
日报依赖股票池、FMP key 和定时任务，不作为第一眼演示。

## 现场最短路径

在老板 Windows 电脑上打开 PowerShell：

```powershell
git clone https://github.com/<your-account>/ai-investment-system-kit.git
cd ai-investment-system-kit
.\scripts\windows\00-check-prereqs.ps1
.\install.ps1 -TargetDir "D:\投研工作台"
.\scripts\windows\02-open-configs.ps1 -TargetDir "D:\投研工作台"
```

安装完成后按提示填写：

- `D:\投研工作台\config\daily-watchlist.env`
- `D:\投研工作台\config\feishu.env`
- `D:\投研工作台\config\daily-watchlist-watchlist.md`

然后验证：

```powershell
.\scripts\windows\04-healthcheck.ps1 -TargetDir "D:\投研工作台"
.\scripts\windows\03-test-feishu-webhook.ps1 -TargetDir "D:\投研工作台" -Text "AI 投研系统飞书测试"
.\scripts\windows\07-company-research-demo.ps1 -TargetDir "D:\投研工作台" -Company "NVIDIA" -Ticker "NVDA" -SendFeishu
.\scripts\windows\05-run-daily-report.ps1 -TargetDir "D:\投研工作台" -SendFeishu
```

## 3 小时现场节奏

```text
0:00-0:20  环境检查：Git / Python / Codex / 网络 / 目录 / 飞书群
0:20-0:45  clone 本仓库，创建 D:\投研工作台
0:45-1:10  复制 starter-workspace，检查 AGENTS.md / wiki / output / hypothesis
1:10-1:45  跑公司研究 demo，让老板看到第一份深挖报告
1:45-2:05  飞书 webhook 测试，推送研究摘要到老板手机
2:05-2:35  配置内置 daily-watch，填写 FMP key 和 5-10 只测试股票
2:35-2:50  生成第一份日报骨架，验证后续自动化路径
2:50-3:00  交付老板说明与维护恢复手册；有余量再注册定时任务
```

## 什么已经封装

- `starter-workspace/`: AI Workspace Hub 的最小文件协议骨架。
- `starter-workspace/tools/daily-watch/`: 作者新版内置的 Daily Watchlist 能力。
- `scripts/windows/`: Windows 安装、公司研究 demo、飞书测试、日报运行、健康检查脚本。
- `templates/`: 老板使用说明、维护恢复手册、咒语手册、日报模板。

## 什么不能提前封装

- Codex 登录态或 OpenAI API key。
- FMP / Tushare / DeepSeek 等 API key。
- 飞书 webhook URL 和 secret。
- Windows 定时任务的实际注册状态。
- 老板电脑上的网络、权限和休眠策略。

这些必须在现场配置，但脚本会把需要填写的文件和验证命令准备好。

## 首发验收标准

- `D:\投研工作台` 中存在 `AGENTS.md`、`wiki/`、`output/`、`hypothesis/`。
- 内置 daily-watch 配置完成，`python tools\daily-watch\scripts\check_setup.py` 能运行。
- 能生成一份公司深挖报告到 `output\research\`。
- 飞书群能收到测试消息和研究摘要。
- 能生成一份本地日报骨架。
- 老板知道只需要看飞书和使用 `README-老板使用说明.md`。
