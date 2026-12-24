#!/usr/bin/env bash
# 驗證並建置 personal-team plugin 的 Claude Code 版本（需要已安裝 AI-DLC v2 的 aidlc 指令）。
#   build-plugin.sh
# 輸出：plugin/personal-team/dist/claude/（含 .claude-plugin/plugin.json 與 marketplace.json，不進 git）
set -euo pipefail

command -v aidlc >/dev/null 2>&1 || {
  echo "找不到 aidlc 指令，請先安裝 AI-DLC v2（見 INSTALL.md）" >&2; exit 1; }

cd "$(dirname "$0")/../plugin/personal-team"
aidlc plugin validate
aidlc plugin build claude
echo "完成：$(pwd)/dist/claude"
