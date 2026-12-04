# AI-DLC 協作交付團隊範本

用 `scripts/apply-template.sh <專案目錄>` 把範本複製到專案，讓每個專案用相同的 AI-DLC 協作交付團隊與規則。

## 內容

```
template/
├── agent-team/.claude/                      ← 協作交付團隊
│   ├── agents/                              pm、ba、designer、developer、reviewer、qa
│   └── aidlc-team/                          protocol.md（共用協定）、prompts.md（操作提示詞）、VERSION
└── skill/.claude/
    ├── settings.json                        權限關卡
    └── skills/
        ├── aidlc-v1/                        AI-DLC 階段流程（上游 v1.0.1 + Personal Team 本地規則）
        ├── personal-team-standards/         Personal Team 規範 PTEAM-01～07（一律套用）
        ├── backend-api-standards/           後端 API 規範 BE-01～08
        ├── frontend-standards/              前端規範 FE-01～08（Vue 2／3）
        ├── aws-cdk-standards/               AWS CDK 規範 CDK-01～08
        └── quality-gates/                   scripts/detect-modules.sh、scripts/run-quality-gates.sh
```

套用後專案執行流程時產生的紀錄（不在範本內，由 PM 建立）：

```
aidlc-docs/
├── <YYMMDD>-<label>/             一項工作：aidlc-state.md、audit.md、team-log.md、各階段產物
├── _shared/reverse-engineering/  逆向工程成果，所有工作共用
├── .active                       目前工作（不進 git）
├── .gitignore                    排除 .active
└── .gitattributes                標成 generated，PR 中預設折疊
```

## 協作交付團隊

**人員 ↔ PM agent → BA／設計師／開發者／審查者／QA**，各階段怎麼做依規則庫的 `rule-details/`。

| 角色 | 負責 | 工具 |
| --- | --- | --- |
| PM（主 session） | 與人員對話、核准 gate、派工、回饋迴圈、**檢視進度**、**問題追蹤**（`team-log.md` 的未解問題表）；唯一寫 `aidlc-state.md`、`audit.md`、`team-log.md` | `Agent(ba, designer, developer, reviewer, qa)`、讀寫檔、`AskUserQuestion`、Bash（偵測腳本、`date`） |
| BA | Requirements Analysis、User Stories、NFR Requirements | 讀寫檔 |
| 設計師 | Reverse Engineering、Application Design、Units Generation、Functional／NFR／Infrastructure Design；產出介面規格、資料模型與 migration、AWS 資源變更清單 | 讀寫檔、codebase-memory-mcp 查詢（選用） |
| 開發者 | Code Generation（測試先行：紅燈 → 綠燈）、依回饋修正、產出 `changes.diff` | 讀寫檔、Bash、codebase-memory-mcp 查詢（選用） |
| 審查者 | 以 diff 為範圍的程式碼、安全與品質審查 | **唯讀**；codebase-memory-mcp 查詢（選用，例如 `detect_changes`） |
| QA | Build and Test：執行品質門檻（protocol.md 第 5.4 節）、驗收測試與修正驗證 | 讀檔、寫測試文件、Bash |

回饋迴圈（審查者 → 開發者、QA → 開發者、開發者 → BA／設計師）一律經 PM 轉送，每個迴圈最多 3 輪，紀錄在 `aidlc-docs/<工作>/team-log.md`。

**工作目錄**：每項工作放在 `aidlc-docs/<YYMMDD>-<label>/`（state、audit、team-log 與產物），逆向工程共用 `aidlc-docs/_shared/reverse-engineering/`，目前工作記在不進 git 的 `aidlc-docs/.active`（`protocol.md` 第 2.2 節）。多人各自在 branch 做不同工作時，merge 不會衝突。

subagent 不會自動載入 `SKILL.md` 開頭的 Personal Team 本地規則，所以在 `protocol.md` 重申：繁體中文（第 5 節）、擴充預設值（Security 啟用、Resiliency／PBT 停用）與 Personal Team 規範一律套用（第 5.1 節）。**修改本地規則時，`SKILL.md` 與 `protocol.md` 要一起改。**

> [!warning] 限制
> - 只有「審查者唯讀」與「PM 只能派這 5 個角色」由 `tools` 強制；其餘檔案所有權（例如 BA 只寫 `aidlc-docs/`）與核准 gate 都是 prompt 層級，再以權限關卡補強程式碼寫入
> - subagent 不能直接問人員（`AskUserQuestion` 會被移除），所有問題都經 PM 轉達
> - 每次交接都會重新讀取資料，token 用量較高；小需求 PM 會走 `protocol.md` 第 8 節的小型變更捷徑

## Personal Team 本地規則

| 規則 | 效果 |
| --- | --- |
| 語言規則 | 對話與 `aidlc-docs/` 文件一律繁體中文；`[Answer]:`、檔名、`aidlc-state.md` 欄位維持原樣 |
| 擴充預設值 | **Security 預設啟用**；Resiliency、Property-Based Testing 預設停用；三者都不提問，要調整就說「啟用 Resiliency」「關閉 Security」等；不適用的規則標示 N/A |
| Personal Team 規範（PTEAM-01～07） | 部署只走 CI + OIDC、AWS 資源用 CDK、IAM 最小權限、機密不進 repo、破壞性變更標示與 `cdk diff`、自動化測試、EAC_Wiki 唯讀；違反時該階段不能繼續 |

## 規範 Skill 與技術模組

規範都是**獨立的 Skill**：在 AI-DLC 流程中由團隊角色套用，**平常直接用 Claude Code 開發時也會依 description 自動載入**。

| Skill | 內容 | 何時套用 |
| --- | --- | --- |
| `personal-team-standards` | PTEAM-01～07 | 一律；團隊角色以 `skills:` 預先載入 |
| `backend-api-standards` | BE-01～08 | 偵測到後端 API（`fastify`、`express`、`@nestjs/core` 等） |
| `frontend-standards` | FE-01～08（Vue 2／3；React 等其他框架只套用通用部分） | 偵測到前端（`vue` 依版本判定 2／3、`react` 等） |
| `aws-cdk-standards` | CDK-01～08 | 偵測到 `cdk.json` 或 `aws-cdk-lib` |
| `quality-gates` | `detect-modules.sh`（偵測技術模組）、`run-quality-gates.sh`（依專案跑 test、lint、typecheck、build、npm audit、cdk synth、gitleaks） | PM 偵測模組、QA 跑門檻時執行；平常也可以請 Claude「跑品質門檻」 |

- monorepo 依子目錄分別偵測；專案 `AGENTS.md` 的聲明優先
- 腳本只讀取專案、執行已設定的工具，不安裝套件、不修改檔案、不部署
- 想讓所有專案都套用規範（不只 AI-DLC 專案）：把這些 Skill 資料夾複製到 `~/.claude/skills/`

## 核准模式、風險分級與品質門檻

目標是「人在迴圈外監控」：人力審查集中在前期的規格與設計，實作交給自動品質門檻。

- **停點**（`protocol.md` 第 5.2 節）：ⓐ 規格與介面確認、ⓑ 資料模型與基礎設施設計確認、ⓒ 最終交付（品質門檻全過後）
- **模式**：自動（只停 ⓒ）／標準（ⓐⓒ）／強化（ⓐⓑⓒ，高風險檔案逐行審查）／嚴格（每階段）
- **預設依風險**（第 5.3 節）：低 → 自動、中 → 標準、高 → 強化；破壞性介面變更、有狀態資源、資源取代、IAM `*` 會自動升級為高風險
- **品質門檻**（第 5.4 節）：依專案自動偵測（測試、介面契約、lint／型別檢查、`npm audit`、機密掃描、`cdk synth`／CDK 測試／`cdk-nag`），沒設定的標 N/A；未過自動退回開發者
- **單元切分**（第 8 節）：單元是一起交付、一起回滾的批次，預設 1 個、上限 5 個，只有部署或回滾邊界不同時才切分（基礎設施與 migration 先、API 後）；範圍外的既有問題列為 P-xx，不算 blocking
- 自動往下的階段記為「自動通過」，不會寫成人員核准

## 證據與測試先行

- **EVIDENCE**（`protocol.md` 第 6 節）：每個角色回報都要附實際執行的指令與結果；開發者要有 TDD 紅燈與綠燈，QA 要有每條驗收標準的驗證結果，缺少時 PM 派回
- **TDD**（`protocol.md` 第 7.1 節）：先寫失敗的測試，再寫實作；沒有可測邏輯的變更可例外
- **審查範圍**：開發者把既有檔案的變更存成 `aidlc-docs/<工作>/construction/<unit>/code/changes.diff`，審查者以此與新增檔案為範圍

## codebase-memory-mcp（選用）

`protocol.md` 第 2.1 節。設計師、開發者、審查者的 `tools` 已列入查詢類工具（`mcp__codebase-memory-mcp__*`）；專案沒有設定這個 MCP 時，這些工具不會出現，角色照常使用 Read／Grep／Glob（已實測不影響 agent 運作）。

## 權限關卡

`.claude/settings.json`：

| 規則 | 內容 |
| --- | --- |
| `ask`（寫入前一定確認，`acceptEdits` 也一樣） | `**/migrations/**`、`**/migration/**`、`**/*.sql`、`**/infra/**`、`**/cdk/**`、`**/cdk.json`、`**/*-stack.ts`、`**/*Stack.ts`、`**/*.stack.ts`、`**/.github/workflows/**`、`**/auth/**`、`**/.env*` |
| `deny`（直接拒絕） | `cdk deploy`、`cdk destroy`、`sam deploy`、`aws cloudformation deploy`、`aws cloudformation delete-stack`、`git push --force`／`-f`（含 `npx` 形式） |
| 一般程式碼 | 不詢問，交給品質門檻與審查者 |

- 專案已有 `.claude/settings.json` 時 `apply-template.sh` 會 SKIP，請手動合併 `allow`、`ask`、`deny` 三個清單
- 專案的 migration 或 IaC 在其他路徑時，在專案的 `settings.json` 補上
- `allow` 只放唯讀或低風險的指令（偵測與門檻腳本、`date`）；不要把高風險路徑或部署指令加進 `allow`（`allow` 也蓋不過 `ask`；路徑規則只認 `Edit(path)`，`Write(path)` 不會生效）
- `deny` 只比對指令文字，不是安全邊界；真正的防線是本機不放可部署的 AWS 憑證。`bypassPermissions` 模式下規則無效
- 不要把 `.md` 加入 `ask`，`aidlc-docs/` 需要自由寫入

實測（2026-11-26）：`acceptEdits` 模式下 `src/app.js` 直接寫入；`infra/lib/api-stack.ts`、`db/migrations/001.sql` 被擋下要求確認；`cdk deploy --all` 被拒絕。

## 更新上游版本

見 `skill/.claude/skills/aidlc-v1/UPSTREAM.md`。

## 更新範本

1. 在 `Personal-AI-DLC` 從最新 `main` 開 branch 修改 `template/`，在拋棄式目錄套用後用 `claude --agent pm` 跑一次小需求，再開 PR
2. merge 後，到各專案刪除範本管理的檔案（見 `INSTALL.md`「重新安裝」）後重跑 `apply-template.sh`（`settings.json` 有自訂內容時手動比對），以 PR 帶入
