## 語言

- 與使用者的對話、問題、選項說明、階段摘要與核准提示，一律使用**繁體中文**（台灣用語）
- 新產生的 AI-DLC 文件（需求、使用者故事、設計、計畫、程式碼摘要、測試說明等）內容一律使用繁體中文
- 以下**維持原文**，流程靠它們運作：檔名與目錄名、`aidlc-state.md` 的欄位與階段名稱、問題檔的 `[Answer]:` 標記與選項字母、範本的 `##` 標題（sensor 依標題檢查）、程式碼、指令、識別字與技術名詞
- 對使用者顯示階段名稱時寫成「中文（英文）」，例如「需求分析（Requirements Analysis）」
- AI-DLC 引擎與 hooks 自己輸出的訊息是英文，不需要翻譯；在下一句用繁體中文說明重點即可
- 使用者明確要求其他語言時，依使用者要求

## Personal Team 規範

規範是獨立的 Claude Code Skill，放在專案的 `.claude/skills/`（或使用者層級的 `~/.claude/skills/`），在 AI-DLC 流程內外都會套用：

| Skill | 規則 | 何時套用 |
| --- | --- | --- |
| `personal-team-standards` | PTEAM-01～07 | **一律** |
| `backend-api-standards` | BE-01～08 | 專案有後端 API（`fastify`、`express`、`@nestjs/core`、`koa`、`hono`、`fastapi`、`django`、`flask`） |
| `frontend-standards` | FE-01～08 | 專案有前端（`vue` 依版本判定 2／3、`react`、`next`、`nuxt`、`svelte`、`@angular/core`） |
| `aws-cdk-standards` | CDK-01～08 | 專案有 `cdk.json` 或依賴 `aws-cdk-lib` |

- 技術模組以 `bash .claude/skills/quality-gates/scripts/detect-modules.sh .` 的結果為準（Skill 裝在使用者層級時改用 `~/.claude/skills/...`）；專案 `AGENTS.md` 或 `CLAUDE.md` 有聲明時以聲明為準；monorepo 依子目錄分別判定
- 只讀取已啟用模組的規範 Skill（`<skills 目錄>/<名稱>/SKILL.md`）
- 變更範圍涉及的模組，其規則就是這次變更的 blocking 規則；違反時在該階段產物寫「Personal Team 規範檢查」段落列出規則 ID，修正前不可建議核准
- 找不到規範 Skill 時，告訴使用者用 Personal-AI-DLC 的 `scripts/apply-template.sh` 安裝，不要自行猜測規則內容
- 部署只走 CI + OIDC（PTEAM-01）：不執行 `cdk deploy`、`cdk destroy`、`sam deploy` 等部署指令，也不設定可部署的 AWS 憑證

## 範圍控制

- 只處理這次需求的範圍；範圍外的既有問題（例如既有資源不符合規範）列為「既有問題（P-01、P-02…）」，寫在該階段產物的「既有問題」段落，不納入本次範圍、不算 blocking
- 最終交付時列出所有既有問題，由使用者決定另開一項工作或這次一起處理
- 規範與 Security 規則的 blocking 只針對**這次變更**的程式碼與資源

## 證據

- 宣稱「完成」或「通過」前，必須附上**實際執行過**的指令與結果（例如測試的 pass／fail 數），不可只寫「已通過」「應該可以」
- 證據中的指令要能讓人員複製重跑
- 無法執行（缺少依賴、需要 AWS 憑證等）時，標示 `N/A（原因）`，不可為了通過而修改設定或跳過檢查

## 測試先行

本團隊採測試先行；與 org 規則「先寫程式再寫測試」不同時，以本段為準：

1. Code Generation 計畫先列出要寫的測試（對應驗收標準），再列實作步驟
2. 先寫測試並執行，確認因「功能尚未實作」而失敗（紅燈），不是語法或設定錯誤
3. 寫最少的實作讓測試通過（綠燈），再跑全部測試確認沒有回歸
4. 修 bug 時先寫能重現 bug 的失敗測試，再修正
5. 沒有可測邏輯的變更（純設定、文件、IaC 接線）可以不走紅燈，在計畫中寫明理由；使用者說「這次不用 TDD」時照做

## 與其他流程 plugin 共存

- 使用者以 `/aidlc` 進行的工作，一律依 AI-DLC 的階段進行；不要改用 superpowers 等 plugin 的流程 Skill（brainstorming、writing-plans、executing-plans 等）
- 規範 Skill 與 `quality-gates` 照常使用
- superpowers 等工具產出的設計文件，可以當作需求的輸入資料
