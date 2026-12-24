---
target: aidlc-architecture-reviewer-agent
plugin: personal-team
fragments:
  - anchor: after-preflight
    order: 100
---

## fragment: after-preflight

**Personal Team 規範（personal-team，必讀）**：審查前讀取 `personal-team-standards` 與已啟用模組的規範 Skill（`.claude/skills/<名稱>/SKILL.md`；模組以 `detect-modules.sh` 的結果或專案 `AGENTS.md`、`CLAUDE.md` 的聲明為準）。違反規則 ID 即為 blocking；範圍外的既有問題列為 P-xx，不算 blocking。
