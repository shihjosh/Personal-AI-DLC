# Changelog

Personal-AI-DLC 的版本紀錄。版本號存在 `plugin/personal-team/.aidlc-plugin/plugin.json` 的 `version`（v1.x 存在 `template/agent-team/.claude/aidlc-team/VERSION`）。

## 版本規則（SemVer）

| 變更 | 版本 | 例子 |
| --- | --- | --- |
| **MAJOR**：已套用的專案需要調整才能繼續使用 | `2.0.0` | 改用不相容的上游版本、移除規則、plugin 結構改變 |
| **MINOR**：新增或改變行為，舊專案重新套用即可 | `1.1.0` | 新增規則、門檻、角色能力；調整預設值 |
| **PATCH**：不改變行為 | `1.0.1` | 錯字、說明文字、文件 |

每個修改 `plugin/` 或 `template/` 的 PR 都要：更新 `plugin.json` 的 `version`、在本檔最上方新增版本段落。合併後建立 git tag（`v<版本>`）。

## [2.1.0] - 2026-12-24

Claude Code 啟動時顯示的 AI-DLC 公告改為繁體中文。已套用的專案重跑 `apply-template.sh` 即可。

- `template/skill/.claude/settings.json` 新增 `companyAnnouncements`：繁體中文的階段、stage 縮寫、流程範本（scope，加上「適用」欄並依工作大小排序）、流程與提示
- `apply-template.sh`：專案的 `companyAnnouncements` 沒有設定或仍是 AI-DLC 的英文預設時換成繁體中文版，自訂過的不動；AI-DLC 之後執行 `aidlc config` 會保留這個值
- `INSTALL.md`、`template/README.md` 同步說明

## [2.0.0] - 2026-12-23

改以上游 AI-DLC v2（awslabs/aidlc-workflows `>=2.12.0`）為準，移除 v1 的「PM＋5 個角色」與規則庫，Personal Team 的客製改成 v2 plugin。**已套用的專案要依 `INSTALL.md`「從 v1 升級」重新設定。**

### 移除

- `template/agent-team/`：PM、BA、設計師、開發者、審查者、QA agent，`protocol.md`、`prompts.md`、`VERSION`
- `template/skill/.claude/skills/aidlc-v1/`：上游 v1.0.1 規則庫與本地規則（語言、工作目錄、擴充預設值、技術模組、核准模式、單元切分）
- 工作目錄 `aidlc-docs/<YYMMDD>-<label>/`：改用 v2 的 `aidlc/spaces/<space>/intents/`
- 依風險的核准模式（自動／標準／強化／嚴格）：改用 v2 的 scope 與 `--plan-approval`、`--guard-policy` 等設定
- 擴充預設值（Security 啟用）：改由 v2 的 devsecops agent 與 scope 決定

### 新增：`plugin/personal-team/`

- `memory/rules.md`（所有 stage）：繁體中文、Personal Team 規範與技術模組、範圍控制（既有問題 P-xx）、完成要有證據、測試先行、與 superpowers 共存
- `memory/phases/inception.md`：需求要寫介面與可測的驗收標準、深度預設最高 Standard、高風險標示、單元切分（預設 1 個、上限 5 個）
- `memory/phases/construction.md`：資料模型與 AWS 資源變更清單、審查清單、品質門檻
- `contributions/agents/`：developer、architecture-reviewer、quality agent 開始工作前讀取規範 Skill
- `contributions/construction/build-and-test.md`：Step 9a 執行 `run-quality-gates.sh`，未過就修正重跑，3 輪仍失敗才交給人員

### 變更

- `scripts/apply-template.sh`：只套用規範 Skill 與 `quality-gates`，並把權限關卡**合併**進 `aidlc config` 產生的 `.claude/settings.json`（需要 Node.js）
- 新增 `scripts/build-plugin.sh`：`aidlc plugin validate` + `aidlc plugin build claude`
- 新增 `PROMPTS.md`：v2 的操作提示詞速查表，含 v1 角色與 v2 agent、模型設定的對照
- `personal-team-standards`：違規紀錄改寫在階段產物，機密規則涵蓋 `aidlc/`
- `INSTALL.md`、`README.md`、`template/README.md`、`AGENTS.md` 改寫為 v2 架構；`INSTALL.md` 說明 plugin 安裝範圍選 local、v1 與 v2 專案並存、從 v1 升級的步驟，以及安裝時常見的訊息（PATH、lock、Setup check、MCP server）

### 未驗證

- plugin 尚未在實際專案組合與執行；`build-plugin.sh`、`apply-template.sh` 的合併尚未實測
- `aidlc config models --model` 是否接受 `sonnet`／`opus` 別名

## [1.5.0] - 2026-12-09

依角色指定模型，減少 token 用量與等待時間。舊專案重新套用範本即可；已套用的專案要手動在 `.claude/agents/*.md` 加上 `model:`（`apply-template.sh` 不覆蓋既有檔案）。

- `ba.md`、`designer.md`、`qa.md`：`model: sonnet`
- `developer.md`、`reviewer.md`：`model: opus`
- `pm.md` 不指定，沿用 `claude --agent pm` 啟動時的模型
- `prompts.md` 第 11 節、`README.md` 同步說明

## [1.4.0] - 2026-12-04

單元切分改為「一起交付、一起回滾的批次」，修正工作被切得過細的問題。舊專案重新套用範本即可；進行中的工作可以對 PM 說「單元太細，合併成 ○ 個」。

- `protocol.md` 第 8 節改為「單元切分與範圍控制」：
  - 單元預設 1 個、上限 5 個（超過時任何模式都停下請使用者同意）；不再依 endpoint、FR 或 user story 一對一切分，移除「約 300 行」的目標
  - 只有部署或回滾邊界不同時才切分；每個單元標明要執行的 Construction 階段
  - 範圍外的既有問題列為 P-xx（回報 ITEMS 嚴重度 `existing`），不算 blocking，在最終交付由使用者決定
  - 需求深度預設最高 Standard
- `aidlc-v1/SKILL.md` 新增本地規則「單元切分與範圍」，`UPSTREAM.md` 第 11 項
- `designer.md`：Units Generation 依第 8 節切分
- `pm.md`：單元切分與範圍、`team-log.md` 的「既有問題」表格、新增指令「單元太細，合併成 ○ 個」「P-01 另開一項工作／這次一起做」
- `prompts.md`、`README.md`、`template/README.md` 同步

## [1.3.1] - 2026-12-03

與 superpowers 交替使用：用 `claude` 走 superpowers、用 `claude --agent pm` 走 AI-DLC。只影響同時裝了 superpowers 等流程 plugin 的情況，依 `INSTALL.md` 重新安裝即可。

- `pm.md` 新增「與 superpowers 等流程 plugin 共存」：PM session 不使用 superpowers 的流程 Skill（brainstorming、writing-plans、executing-plans 等），照 AI-DLC 派工；規範 Skill 照常使用；superpowers 的設計文件可當需求輸入
- `protocol.md` 第 1 節：本協定優先於 plugin 的流程 Skill
- `INSTALL.md` 新增「與 superpowers 交替使用」；`README.md` 安裝與啟動補一行說明

## [1.3.0] - 2026-12-03

參考上游 AI-DLC v2 的 intent：`aidlc-docs/` 改為**一項工作一個目錄**，多人在各自的 branch 進行不同工作時 merge 不會衝突。紀錄結構改變，但 PM 會在啟動時提議搬移舊紀錄，已套用的專案不需要手動調整，所以列為 MINOR。

### 升級

- 依 `INSTALL.md` 重新安裝；不需要再把 `aidlc-docs/` 改名備份
- 舊的單一 `aidlc-docs/`：PM 啟動時會提議搬移（舊紀錄 → `aidlc-docs/<YYMMDD>-legacy/`，逆向工程 → `aidlc-docs/_shared/reverse-engineering/`），同意即可

### 工作目錄

- 每項工作放在 `aidlc-docs/<YYMMDD>-<label>/`：`aidlc-state.md`、`audit.md`、`team-log.md` 與各階段產物；上游規則中的 `aidlc-docs/` 路徑一律對應到此目錄
- 逆向工程改放 `aidlc-docs/_shared/reverse-engineering/`，所有工作共用
- 目前工作記在 `aidlc-docs/.active`（不進 git）；PM 建立 `aidlc-docs/.gitignore` 與 `aidlc-docs/.gitattributes`（紀錄在 PR 中預設折疊）
- PM 新增指令：「列出工作」「切換到 ○○」「開新工作：<需求>」「這項工作完成」；有進行中的工作時收到無關的新需求，先問要開新工作還是併入
- 未採用上游 v2 的 audit 依 clone 分片與 Unit 認領（需要工具支援）；一項工作同一時間只由一個人進行

### 文件

- `INSTALL.md` 新增「舊專案導入」：先跑品質門檻確認基準、專案 `AGENTS.md` 設定、第一個需求與逆向工程、紀錄保存方式
- `INSTALL.md` 說明啟動指令（`claude --agent pm`、`CLAUDE_CODE_FORK_SUBAGENT=0`）的意思
- `README.md` 新增「工作紀錄與多人協作」

## [1.2.0] - 2026-11-26

依 Anthropic「Don't Build Agents, Build Skills」的做法：知識放進可組合、可重用的 Skill，重複性工作交給腳本。舊專案依 `INSTALL.md` 重新安裝（要刪除的範本檔案清單已更新）；`settings.json` 不會被覆蓋，沒有自訂過就先刪除再套用，有自訂就手動合併 `allow`／`ask`／`deny`。

### 規範改為獨立的 Skill

- `personal-team-standards`（PTEAM-01～07）、`backend-api-standards`（BE-01～08）、`frontend-standards`（FE-01～08）、`aws-cdk-standards`（CDK-01～08）從 `aidlc-v1/rule-details/extensions/personal-team/` 搬出，成為各自的 Skill，附 `description`
- 平常直接用 Claude Code 開發（不經 PM）時，也會依描述自動載入對應規範
- 團隊角色（BA／設計師／開發者／審查者／QA）以 `skills: personal-team-standards` 預先載入；技術模組規範依偵測結果讀取

### 腳本

- 新增 `quality-gates` Skill：
  - `scripts/detect-modules.sh`：偵測後端 API／前端（Vue 2／3、Vuex／Pinia、Vite、vue-tsc）／AWS CDK，支援 monorepo 與 Python 後端
  - `scripts/run-quality-gates.sh`：依專案設定執行 test、lint、typecheck、build、vue-tsc／tsc、npm audit、cdk synth、gitleaks，輸出 PASS／FAIL／N/A 結果表；FAIL 時 exit 1；不安裝套件、不修改檔案、不部署
- PM 以腳本偵測技術模組（PM 新增 `Bash` 工具）；QA 先執行門檻腳本，再補腳本沒涵蓋的項目
- `settings.json` 新增 `allow`：`detect-modules.sh`、`run-quality-gates.sh` 兩支腳本（`.claude/skills/...` 與 `~/.claude/skills/...` 兩種寫法）以及 `date` 免確認；`deny` 補上不帶參數的 `cdk destroy`、`npx cdk deploy`、`npx cdk destroy`、`sam deploy`；需先在專案接受信任對話框才生效（`INSTALL.md` 已補說明）
- `team-log.md` 時間戳記改用 `date -u` 取得實際時間，不再由模型估計

## [1.1.0] - 2026-11-26

依技術領域模組化，支援前端、後端、AWS CDK 任意組合的專案（含 monorepo）。舊專案重新套用即可。

### 技術模組

- 新增 `rule-details/extensions/personal-team/` 下的三個模組，PM 在 Workspace Detection 依專案自動偵測啟用（monorepo 依子目錄），專案 `AGENTS.md` 聲明優先：
  - 後端 API（BE-01～08）：輸入驗證、安全的錯誤回應、授權與 IDOR、介面向後相容、參數化查詢與分頁、migration 可回滾、外部呼叫 timeout、API 整合測試
  - 前端 Vue 2／Vue 3（FE-01～08）：XSS（`v-html`）、前端變數無機密與 token 處理、依 API 契約串接、載入／錯誤／空狀態、路由守衛、無障礙、不新增 Vue 2 專屬依賴、元件測試；沿用各子專案既有寫法（Vuex／Pinia、Options／Composition API）
  - AWS CDK（CDK-01～08）：有狀態資源 `RETAIN`、logical ID 穩定、最小權限、安全群組、加密與存取記錄、環境不寫死、assertions 測試、cdk-nag suppression 需理由
- 偵測結果記錄在 `aidlc-state.md` 的 `## Tech Modules`；可對 PM 說「這個專案沒有前端」「這是 Vue 3 專案」調整

### 流程

- 風險分級新增前端欄（低：文案、樣式；中：新頁面、API 串接；高：登入與權限流程、路由守衛、付款、全域狀態、Vue 2 → 3 遷移）；跨模組時取最高等級
- 品質門檻新增前端：`build` 必須成功，有設定時跑元件測試與 e2e；Vue 3 + TypeScript 用 `vue-tsc --noEmit`
- 單元順序：CDK 資源 → DB migration → 後端 API → 前端；同一單元不同時改後端與前端
- 設計師產出前端的畫面流程、元件拆分、狀態管理與 API 串接；審查者依模組規則 ID 判定

## [1.0.0] - 2026-11-26

第一個正式版本：依《AI-DLC：協作交付團隊》圖建立的協作交付團隊，規則庫為 [awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows) v1.0.1。

### 團隊

- PM（主 session，`claude --agent pm`）統籌 BA／設計師／開發者／審查者／QA；審查者唯讀；三條回饋迴圈經 PM 轉送、最多 3 輪
- PM 提供檢視進度與問題追蹤（`team-log.md` 的未解問題表）
- `scripts/apply-template.sh` 與 `INSTALL.md`（Windows Git Bash／PowerShell、Ubuntu）
- 操作提示詞速查表 `.claude/aidlc-team/prompts.md`：可以對 PM 說的話與可調整的設定；問 PM「有哪些指令」會列出

### 規則庫（v1.0.1 + Personal Team 本地規則）

- 對話與 `aidlc-docs/` 文件一律繁體中文
- 擴充預設值：Security 啟用；Resiliency、Property-Based Testing 停用；三者都不提問
- Personal Team 規範 PTEAM-01～07：部署只走 CI + OIDC、AWS 資源用 CDK、IAM 最小權限、機密不進 repo、破壞性與成本變更標示、自動化測試、EAC_Wiki 唯讀

### 人在迴圈外監控

- 依風險的核准模式：低 → 自動（只停最終交付）、中 → 標準（規格與介面、最終交付）、高 → 強化（再加資料模型與基礎設施設計）；也可指定嚴格
- 自動品質門檻：依專案偵測測試、介面契約、lint／型別檢查、`npm audit`、機密掃描、`cdk synth`／CDK 測試／`cdk-nag`；全過才送到人員面前
- 任務顆粒度：一個單元只做一件事，基礎設施與 migration 先、API 後
- 完成證據（EVIDENCE）、測試先行（TDD）、以 diff 為範圍的審查清單
- 選用 codebase-memory-mcp 查詢工具

### 權限關卡（`.claude/settings.json`）

- `ask`：只擋高風險路徑（migration、SQL、IaC、workflow、auth、`.env`）
- `deny`：本機部署（`cdk deploy`／`destroy`、`sam deploy`、`aws cloudformation deploy`／`delete-stack`）與強制推送
