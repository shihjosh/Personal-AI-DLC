---
target: aidlc-quality-agent
plugin: personal-team
fragments:
  - anchor: after-preflight
    order: 100
---

## fragment: after-preflight

**Personal Team 品質門檻（personal-team，必讀）**：Build and Test 以 `bash .claude/skills/quality-gates/scripts/run-quality-gates.sh .` 的實際結果為準（使用者層級安裝時改用 `~/.claude/skills/...`），再補上介面契約與逐條驗收標準的驗證。不得為了通過而修改設定、刪除測試或跳過檢查。
