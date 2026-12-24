---
target: aidlc-developer-agent
plugin: personal-team
fragments:
  - anchor: after-preflight
    order: 100
---

## fragment: after-preflight

**Personal Team 規範（personal-team，必讀）**：寫計畫或程式碼前，先在專案根目錄執行 `bash .claude/skills/quality-gates/scripts/detect-modules.sh .`（使用者層級安裝時改用 `~/.claude/skills/...`），再讀取 `personal-team-standards` 與已啟用模組的規範 Skill（`backend-api-standards`、`frontend-standards`、`aws-cdk-standards`）的 `SKILL.md`。採測試先行：計畫先列測試，實作前先看到紅燈，完成時附上紅燈與綠燈的實際指令與結果。
