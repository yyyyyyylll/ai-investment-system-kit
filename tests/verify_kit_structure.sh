#!/usr/bin/env bash
set -euo pipefail

required_files=(
  "scripts/windows/07-company-research-demo.ps1"
  "templates/公司深挖报告模板.md"
  "scripts/windows/05-run-daily-report.ps1"
  "README.md"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "missing required file: $file" >&2
    exit 1
  fi
done

grep -q "第一效果：研究一家公司" README.md
grep -q "07-company-research-demo.ps1" README.md
grep -q "codex exec" scripts/windows/07-company-research-demo.ps1
grep -q "公司深挖报告模板" templates/公司深挖报告模板.md
grep -q "tools\\\\daily-watch\\\\scripts\\\\generate_daily_report.py" scripts/windows/05-run-daily-report.ps1
grep -q "starter-workspace/tools/daily-watch" README.md
if grep -q "vendor/daily-watchlist" README.md scripts/windows/*.ps1 templates/*.md; then
  echo "stale vendor/daily-watchlist reference found" >&2
  exit 1
fi

echo "kit structure ok"
