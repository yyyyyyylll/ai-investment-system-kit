# AI Investment System Kit

This repository is an installation kit for a Windows-based AI investment research workspace.

## Operator Goal

The field operator has a 3-hour remote access window on a non-technical user's Windows computer. Prefer repeatable scripts, clear checkpoints, and recoverable partial progress over manual setup.

## Repo Roles

- `starter-workspace/`: prebuilt Markdown-first workspace skeleton derived from AI Workspace Hub.
- `starter-workspace/tools/daily-watch/`: built-in Daily Watchlist capability from the current AI Workspace Hub.
- `scripts/windows/`: PowerShell setup, health check, Feishu test, and scheduled-run helpers.
- `templates/`: user-facing and maintainer-facing handoff documents.
- `docs/superpowers/plans/`: planning documents and deployment rationale.

## Rules

- Never commit real API keys, webhook URLs, Feishu secrets, Codex auth files, or generated reports.
- Treat `参考资料/` as local-only reference material.
- The Windows first-run path is: clone this repo, run `scripts/windows/00-check-prereqs.ps1`, then run `scripts/windows/01-install.ps1`.
- The first production success criterion is: a company research report is generated and its summary reaches the user's phone by Feishu.
- Feishu bidirectional chat and pod2wiki are optional enhancements; they must not block the first handoff.
