# Personal-AI-DLC

**目前版本：v1.5.0**（規則庫：awslabs/aidlc-workflows v1.0.1）・[變更紀錄](CHANGELOG.md)

Personal Team 的 **AI-DLC（AI-Driven Development Lifecycle）協作交付團隊**：在 Claude Code 中以 **PM agent 統籌 BA／設計師／開發者／審查者／QA**，從需求到交付逐階段進行，每個階段由人員核准。

> **人員定方向、PM 統籌、Agent 協作。**

**要開始使用？看 [`INSTALL.md`](INSTALL.md)。可以對 PM 說哪些話、能調整哪些設定，看 [操作提示詞速查表](template/agent-team/.claude/aidlc-team/prompts.md)。**

## 團隊架構

```mermaid
flowchart TB
    USER["人員<br/>訂定目標，並與 PM 檢視進度"] <--> PM["PM agent（主 session）<br/>指導並協調 Agent；追蹤問題解決與交付"]

    PM -->|PM 分派工作並協調團隊| BA["BA<br/>需求與驗收標準"]
    PM --> DES["設計師<br/>使用者流程與方案設計"]
    PM --> DEV["開發者<br/>程式碼與自動化測試"]
    PM --> REV["審查者（唯讀）<br/>程式碼、安全與品質審查"]
    PM --> QA["QA<br/>驗收測試與修正驗證"]

    subgraph FEEDBACK["Agent 間問題回饋（一律經 PM 轉送，每條最多 3 輪）"]
        direction LR
        F1A["審查者"] -->|審查發現 → 程式修正| F1B["開發者"]
        F2A["QA"] -->|測試失敗 → 修正與重測| F2B["開發者"]
        F3A["開發者"] -->|提問 → 釐清或調整| F3B["BA／設計師"]
    end

    BA ~~~ FEEDBACK
    DES ~~~ FEEDBACK
    DEV ~~~ FEEDBACK
    REV ~~~ FEEDBACK
    QA ~~~ FEEDBACK

    classDef person fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef pm fill:#ede9fe,stroke:#7c3aed,color:#4c1d95
    classDef role fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef fb fill:#f9fafb,stroke:#6b7280,color:#374151
    class USER person
    class PM pm
    class BA,DES,DEV,REV,QA role
    class F1A,F1B,F2A,F2B,F3A,F3B fb
```

| 角色 | 負責 | 實作 |
| --- | --- | --- |
| **人員** | 訂定目標，並與 PM 檢視進度；回答問題、核准每個階段 | 只和 PM 對話；問「進度」時 PM 回報目前階段、進行中的迴圈、未解問題與你下一步要做的事 |
| **PM agent** | 指導並協調 Agent；追蹤問題解決與交付 | 主 session（`claude --agent pm`）；管理工作目錄（一項工作一個目錄）；一次派一個角色並等待回報；未解問題記在 `team-log.md`，交付前確認沒有未解的 blocking 問題 |
| **BA** | 需求與驗收標準 | 需求分析、使用者故事、非功能需求 |
| **設計師** | 使用者流程與方案設計 | 逆向工程、應用程式設計、單元拆分、功能／非功能／基礎設施設計；產出**介面規格**（路由、schema、錯誤碼）、**資料模型與 migration**、**AWS 資源變更清單** |
| **開發者** | 程式碼與自動化測試 | 程式碼產生（先寫計畫；只有嚴格模式會停下請你核准計畫）、**測試先行**（紅燈 → 綠燈）、依回饋修正；完成時把變更存成 `changes.diff` 給審查者 |
| **審查者** | 程式碼、安全與品質審查 | **唯讀**（工具強制）；以這次的 diff 為範圍，檢查呼叫端與同類問題，依審查清單（信任邊界、並行、資料存取、資源與韌性、測試、Personal Team 規範）判定 |
| **QA** | 驗收測試與修正驗證 | 執行**品質門檻**（測試、介面契約、靜態分析、相依套件弱點、機密掃描、`cdk synth`／CDK 測試），逐條對照驗收標準；門檻全過才進入交付 |

**Agent 間問題回饋**：subagent 之間無法直接對話，三條回饋一律經 PM 轉送，每條最多 3 輪，超過由人員決定。

| 迴圈 | 觸發 | 處理 |
| --- | --- | --- |
| 審查者 → 開發者 | 審查發現 blocking 問題 | 開發者修正後再審查 |
| QA → 開發者 | 測試失敗 | 開發者修正後 QA 重測，並確認沒有回歸 |
| 開發者 → BA／設計師 | 需求或設計不清楚 | BA／設計師釐清或調整；改變已核准內容時先請人員核准 |

## 工作流程

PM 依 AI-DLC 的階段推進，把每個階段派給負責角色。實線框一定執行；虛線框由 PM 依需求複雜度決定。⭐ 是標準模式的停點（ⓐ 規格與介面、ⓒ 最終交付；自動模式只停 ⓒ）；🔶 是**高風險**（DB migration、IAM、有狀態資源等）時多停的設計確認（ⓑ）；✋ 是**嚴格**模式才停的其他階段。其餘階段給一行摘要就自動往下，**人力審查集中在前期的規格與設計，實作交給自動品質門檻**。

```mermaid
flowchart TD
    START(["人員訂定目標<br/>claude --agent pm，輸入需求"]) --> WD

    subgraph INCEPTION["🔵 構思階段（Inception）：決定做什麼、為什麼做"]
        WD["工作區偵測 · PM<br/>detect-modules.sh 偵測技術模組"]
        RE["逆向工程 · 設計師 ✋<br/>僅既有專案"]
        RA["需求分析 · BA ⭐ⓐ<br/>需求、驗收標準、介面規格"]
        US["使用者故事 · BA ✋"]
        WP["流程規劃 · PM ✋<br/>決定要執行哪些階段"]
        AD["應用程式設計 · 設計師 ✋"]
        UG["單元拆分 · 設計師 ✋"]
        WD --> RE --> RA --> US --> WP --> AD --> UG
    end

    subgraph CONSTRUCTION["🟢 建構階段（Construction）：每個單元重複一次"]
        FD["功能設計 · 設計師 🔶ⓑ<br/>資料模型與 migration"]
        NR["非功能需求 · BA ✋"]
        ND["非功能設計 · 設計師 ✋"]
        ID["基礎設施設計 · 設計師 🔶ⓑ<br/>AWS 資源變更清單"]
        CG["程式碼產生 · 開發者 ✋<br/>測試先行：紅燈 → 綠燈"]
        CR["程式碼審查 · 審查者<br/>依規範 Skill 審查 diff"]
        FD --> NR --> ND --> ID --> CG --> CR
        CR -.->|審查發現 → 程式修正| CG
    end

    UG --> FD
    CR -->|無 blocking| BT["建置與測試 · QA<br/>run-quality-gates.sh 全過才往下"]
    BT -.->|測試失敗 → 修正與重測| CG
    BT --> DONE(["最終交付 ⭐ⓒ：門檻結果、介面對照、資源變更<br/>人員核准後 commit／PR"])

    classDef pm fill:#ede9fe,stroke:#7c3aed,color:#4c1d95
    classDef always fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef cond fill:#f9fafb,stroke:#6b7280,stroke-dasharray:4 3,color:#374151
    class WD,WP pm
    class RA,CG,CR,BT always
    class RE,US,AD,UG,FD,NR,ND,ID cond
```

### 每個階段的互動方式

```mermaid
sequenceDiagram
    actor U as 人員
    participant P as PM agent
    participant R as 負責角色（BA／設計師／開發者／審查者／QA）
    participant D as aidlc-docs/（工作目錄）

    P->>R: 派工（階段、前置產物、修改要求）
    R->>D: 寫入產出或問題檔
    R-->>P: 回報 STATUS／ITEMS
    P->>D: 更新 aidlc-state.md、audit.md、team-log.md
    opt 角色需要人員回答
        P-->>U: 請你在問題檔 [Answer]: 作答
        U->>P: 「完成」
        P->>R: 再派回同一角色
    end
    P-->>U: 說明結果，停下等核准
    alt 要求修改
        U->>P: 說明要改的地方
        P->>R: 轉送修改要求
    else 核准
        U->>P: 「繼續」
        P->>P: 記錄核准，派下一階段的角色
    end
    opt 隨時
        U->>P: 「進度？」
        P-->>U: 目前階段、進行中的迴圈、未解問題、你要做的事
    end
```

## 系統架構

```mermaid
flowchart TB
    subgraph TEAM["Personal-AI-DLC（範本 repo）"]
        direction LR
        TPL["agent-team/<br/>PM + 5 角色 · protocol.md<br/>prompts.md · VERSION"]
        SK["skill/.claude/skills/<br/>aidlc-v1（流程規則庫）<br/>規範 Skill ×4 · quality-gates（腳本）"]
        GATE["settings.json<br/>權限關卡"]
    end

    DOTCLAUDE["專案 .claude/<br/>agents · aidlc-team · skills · settings.json"]

    subgraph USE["開發者電腦（Windows / Ubuntu）"]
        direction LR
        subgraph AIDLC["AI-DLC 流程：claude --agent pm"]
            PM["PM agent<br/>detect-modules.sh 偵測模組"]
            ROLES["BA · 設計師 · 開發者 · 審查者 · QA<br/>依規範 Skill 工作 · QA 跑 run-quality-gates.sh"]
            PM -->|派工與轉送回饋| ROLES
        end
        PLAIN["平常開發：claude<br/>規範 Skill 依情境自動載入"]
    end

    USER(("人員"))
    OUT["專案程式碼與測試<br/>aidlc-docs/：一項工作一個目錄（需求 · 設計 · 紀錄）"]
    PR["GitHub Pull Request<br/>程式碼 + 該工作的紀錄（預設折疊）"]
    GHA["GitHub Actions<br/>建置 · 測試 · cdk diff／deploy"]
    AWS[("AWS")]

    TEAM -->|apply-template.sh| DOTCLAUDE
    DOTCLAUDE -->|載入| USE
    USER -->|目標、核准、進度| PM
    USER -->|一般需求| PLAIN
    AIDLC & PLAIN --> OUT
    OUT -->|git push| PR
    PR -->|review 後 merge| GHA
    GHA -->|OIDC 短期憑證| AWS
```

- **團隊定義**：`template/agent-team/.claude/` 的 6 個 agent、共用協定 `protocol.md`、操作提示詞 `prompts.md` 與 `VERSION`
- **流程規則庫**：PM 依 `aidlc-v1` Skill 的 AI-DLC 階段規則推進（上游 awslabs/aidlc-workflows v1.0.1 + Personal Team 本地規則）
- **規範 Skill**：`personal-team-standards`、`backend-api-standards`、`frontend-standards`、`aws-cdk-standards`，AI-DLC 流程中由團隊角色依技術模組套用；**平常直接用 `claude` 開發時也會依情境自動載入**
- **腳本**：`quality-gates` Skill 的 `detect-modules.sh`、`run-quality-gates.sh`，偵測與門檻結果一致、不靠模型每次推導
- **交付**：程式碼與該工作的紀錄（`aidlc-docs/<工作>/`，PR 中預設折疊）一起進 PR review；部署只由 GitHub Actions 透過 OIDC 執行，開發者電腦不放可部署的 AWS 憑證

## Personal Team 規則（所有角色適用）

| 規則 | 效果 |
| --- | --- |
| 繁體中文 | 對話與 `aidlc-docs/` 文件一律繁體中文；流程用的標記（`[Answer]:`、檔名、`aidlc-state.md` 欄位）維持原樣 |
| 核准模式（依風險） | PM 在流程規劃時判定風險：**低**（補測試、改訊息、不改介面的重構、加 alarm）→ **自動**，只在最終交付停；**中**（新 endpoint、無狀態資源）→ **標準**，停在規格與介面、最終交付；**高**（破壞性介面變更、DB migration、認證授權、IAM、有狀態資源、資源取代）→ **強化**，再多停資料模型與基礎設施設計，審查者逐行審查。可隨時說「用嚴格模式」「用自動模式」覆寫 |
| 擴充預設值 | **Security 預設啟用**；Resiliency、Property-Based Testing 預設停用；三者都不提問。要調整就對 PM 說「啟用 Resiliency」「關閉 Security」等；不適用的規則標示 N/A |
| Personal Team 規範（PTEAM-01～07） | 部署只走 CI + OIDC、AWS 資源用 CDK、IAM 最小權限、機密不進 repo、破壞性與成本變更標示（含 `cdk diff`）、自動化測試、EAC_Wiki 唯讀；違反即為 blocking，審查者逐條檢查 |
| 權限關卡 | `.claude/settings.json`：**高風險檔案**（`migrations/`、`*.sql`、`infra/`、`cdk/`、`*-stack.ts`、`.github/workflows/`、`auth/`、`.env*`）寫入前一定要你確認；**本機部署與強制推送直接禁止**（`cdk deploy`／`destroy`、`sam deploy`、`aws cloudformation deploy`／`delete-stack`、`git push --force`）；一般程式碼交給品質門檻，不再每檔詢問 |
| 規範 Skill | 規範都是**獨立的 Skill**（`personal-team-standards`、`backend-api-standards`、`frontend-standards`、`aws-cdk-standards`）：AI-DLC 團隊角色套用，**平常直接用 Claude Code 開發時也會自動載入**；`quality-gates` Skill 附偵測與品質門檻腳本，結果一致、省 token |
| 技術模組 | 專案可以是**前端（Vue 2／3）、後端 API、AWS CDK** 的任意組合（含 monorepo）；PM 啟動時自動偵測並只套用對應規則：BE-01～08、FE-01～08、CDK-01～08。專案 `AGENTS.md` 的聲明優先；跨模組需求以 API 契約為前後端共同介面，依 CDK → migration → API → 前端 的順序切單元 |
| 品質門檻 | 依專案自動偵測、有設定才執行：測試（含 API 整合測試）、介面契約、lint／型別檢查、`npm audit`、機密掃描、`cdk synth`／CDK 測試／`cdk-nag`；**全部通過才送到你面前**，沒過自動退回開發者。`cdk diff` 需要 AWS 憑證，由 CI（OIDC 唯讀）在 PR 上執行 |
| 單元切分與範圍 | 單元是一起交付、一起回滾的批次，**預設 1 個、上限 5 個**，只有部署或回滾邊界不同時才切分（基礎設施與 migration 先、API 後）；純設定或套件升級只跑程式碼產生與測試。範圍外的既有問題列為 P-xx，不算 blocking，交付時由你決定另開工作或一起做 |
| 角色模型 | BA、設計師、QA 用 **Sonnet**（較快、較省 token），開發者、審查者用 **Opus**（品質關鍵）；PM 沿用啟動時的模型。要調整就改 `.claude/agents/<角色>.md` 的 `model:` |
| 完成要有證據 | 每個角色回報附 EVIDENCE：開發者要有 TDD 紅燈與綠燈的指令與結果，QA 要有每條驗收標準的驗證結果；沒有實際執行結果，PM 視為未完成並派回 |
| 測試先行（TDD） | 開發者先寫測試並確認失敗（紅燈），再寫實作讓測試通過（綠燈）；修 bug 先寫能重現的失敗測試。沒有可測邏輯的變更可例外，或對 PM 說「這次不用 TDD」 |

### 選用：codebase-memory-mcp

專案有設定 [codebase-memory-mcp](https://github.com/DeusData/codebase-memory-mcp)（本機程式碼知識圖譜）時，設計師、開發者、審查者會改用圖查詢（`get_architecture`、`trace_path`、`detect_changes` 等）掌握結構與影響範圍，減少逐檔讀取的 token。沒有設定就照常讀檔，不影響使用。角色只用查詢類工具，不會自行重建索引。

## 工作紀錄與多人協作

參考上游 AI-DLC v2 的 intent 設計：**一項工作一個目錄**，紀錄全部進 git、在 PR 中預設折疊。

```
aidlc-docs/
├── 261203-get-item-by-id/        一項工作：aidlc-state.md、audit.md、team-log.md、inception/、construction/
├── 261204-delete-item/           另一項工作，可以由另一個人在另一個 branch 同時進行
├── _shared/reverse-engineering/  逆向工程成果，所有工作共用
├── .active                       這個 clone 目前在做哪一項（不進 git）
├── .gitignore                    排除 .active
└── .gitattributes                標成 generated，PR 中預設折疊
```

| 情境 | 結果 |
| --- | --- |
| 多人在各自的 branch 做不同工作，再 merge | 不會衝突：每項工作只改自己的目錄 |
| 一個人在不同 session 做不同工作 | 不會衝突：各自的 `aidlc-state.md`；`.active` 每個 clone 一份 |
| 兩項工作同時重做逆向工程 | `_shared/` 可能衝突，保留較新的一份 |
| 兩個人做**同一項**工作 | 不支援：一項工作同一時間只由一個人進行（上游 v2 以工具做 audit 分片與 Unit 認領，本範本未採用） |

PM 指令：「列出工作」「切換到 ○○」「開新工作：<需求>」「這項工作完成」。舊版單一 `aidlc-docs/` 的專案，PM 會在啟動時提議搬到新結構。

## 安裝與啟動

**安裝、重新安裝、更新與使用方式見 [`INSTALL.md`](INSTALL.md)**（Windows／Ubuntu 分開說明）。已有程式碼的專案先看其中的[舊專案導入](INSTALL.md#舊專案導入)。

啟動（在專案目錄）：

```bash
# Git Bash／Ubuntu
CLAUDE_CODE_FORK_SUBAGENT=0 claude --agent pm
```

```powershell
# PowerShell
$env:CLAUDE_CODE_FORK_SUBAGENT = "0"; claude --agent pm
```

- **每個專案第一次啟動時接受「信任這個資料夾」對話框**：之後 `settings.json` 的 `allow` 才會生效，偵測與品質門檻腳本才能免確認執行
- **與 superpowers 交替使用**：用 superpowers 時直接 `claude`，用 AI-DLC 時 `claude --agent pm`；PM 不會使用 superpowers 的流程 Skill（見 `INSTALL.md`）
- **平常開發也適用規範**：規範 Skill 套用到專案後，直接用 `claude`（不經 PM）開發時也會自動載入；想讓所有專案都適用，把規範 Skill 複製到 `~/.claude/skills/`（見 `INSTALL.md`）
- 可以對 PM 說的話與可調整的設定：[操作提示詞速查表](template/agent-team/.claude/aidlc-team/prompts.md)

## 修改團隊（維護者）

```
開 branch → 修改 template/ → 實測 → 開 PR → review → merge 到 main → 通知各專案更新
```

1. 從最新的 `main` 開 branch：`git switch main && git pull && git switch -c feat/<描述>`
2. 修改：
   - 角色：`template/agent-team/.claude/agents/*.md`；共用規則：`template/agent-team/.claude/aidlc-team/protocol.md`
   - 規範：`template/skill/.claude/skills/<規範 Skill>/SKILL.md`（新增規範就新增一個 Skill 資料夾，寫好 `description`）
   - 流程規則庫：`template/skill/.claude/skills/aidlc-v1/`。`rule-details/` 上游檔案不改；客製寫在 `SKILL.md` 開頭，並記錄在 `UPSTREAM.md`
   - 腳本：`template/skill/.claude/skills/quality-gates/scripts/`
   - subagent 不會自動載入 `SKILL.md` 開頭的本地規則，改了本地規則時要同步更新 `protocol.md`
3. 在拋棄式目錄套用後用 `claude --agent pm` 跑一次小需求，確認派工順序、回饋迴圈與核准停點
4. 開 PR（標題與內文用繁體中文），merge 到 `main`
5. **PR merge 後，同一個 branch 再 push 的 commit 不會進 `main`**，要另開新的 PR

## 目前狀態

| 項目 | 狀態 |
| --- | --- |
| 協作交付團隊（PM + 5 角色） | ✅ 對齊架構圖；hello.js 端到端實測通過：PM → BA → PM → 開發者（計畫、核准後實作）→ 審查者 → QA，四個核准停點、`team-log.md` 與未解問題表皆正常 |
| 回饋迴圈（審查者／QA → 開發者、開發者 → BA／設計師） | ⏳ 實測時審查與測試一次通過，迴圈尚未實際觸發，待用較複雜的需求驗證 |
| 規則庫（v1.0.1 + Personal Team 本地規則） | ✅ 繁體中文、Personal Team 規範、權限關卡皆已實測 |
| 權限關卡（高風險路徑 ask、本機部署 deny） | ✅ 實測：`acceptEdits` 下 `src/app.js` 直接寫入；`infra/lib/api-stack.ts`、`db/migrations/001.sql` 被擋下要求確認；`cdk deploy --all` 被拒絕 |
| 完成證據、TDD、以 diff 為範圍的審查 | ✅ 實測（既有專案新增 `divide`、`add` 加型別檢查）：開發者兩輪 TDD 紅燈 → 綠燈（3／10 → 10／10、10／18 → 18／18）並附證據；產出 `changes.diff`，審查者以 diff 為範圍並查呼叫端；QA 驗證 AC-1～19，`npm test` 18 pass／0 fail |
| 規範 Skill 與腳本（v1.2.0） | ✅ 實測：不經 PM 的一般 session 問「新增 DynamoDB table 要注意什麼」，自動載入 `aws-cdk-standards` 與 `personal-team-standards` 並逐條列出 CDK／PTEAM 規則；`detect-modules.sh` 正確偵測 monorepo 四個子專案；`run-quality-gates.sh` 正確回報 PASS／FAIL／N/A 與 exit code。⚠️ 專案的 `allow` 規則需先在該專案互動啟動並接受信任對話框才會生效，否則腳本執行會要求確認（PM 會改用人工判斷） |
| 技術模組（v1.1.0） | ✅ 實測（monorepo：`apps/web` Vue 3、`apps/admin` Vue 2.7、`apps/api` Fastify、`infra` CDK）：四個子專案全部正確偵測（含 Vuex／Pinia），記錄於 `## Tech Modules`，歡迎訊息顯示偵測結果；「後台新增列表頁串接 API」判定為中風險 → 標準模式 |
| 依風險的核准模式 | ✅ 部分實測（Fastify 專案新增 `GET /items/:id`）：PM 判定**中風險** → 標準模式，停點記錄為 ⓐ 規格與介面、ⓒ 最終交付；ⓐ 只呈現介面表（200／400／404）、需求未寫明的假設、驗收標準與範圍外缺口，並自動略過不必要的逆向工程 |
| 品質門檻、高風險升級（migration 情境） | 🔄 已實作，待端到端實測 |
| 與 superpowers 共存（v1.3.1） | 🔄 已加規則（PM 不使用 superpowers 的流程 Skill），待在裝有 superpowers 的環境用 `claude --agent pm` 實測 |
| 工作目錄（v1.3.0） | ✅ 部分實測：兩個 branch 各做一項工作後 merge 無衝突、`.active` 不進 git、`.gitattributes` 標成 generated；PM 依序開兩項工作（`261203-add-sub-function`、`261203-add-mul-function`），各自建立目錄、`.active` 正確切換、逆向工程寫在 `_shared/` 並被第二項工作沿用。🔄 待測：舊版單一目錄搬移、兩個 clone 同時進行 |
| 擴充預設值（Security 啟用；Resiliency、PBT 停用） | ✅ 實測：`aidlc-state.md` 記錄 Security 啟用、Resiliency／PBT 停用（來源「Personal Team 預設」），無問題檔，完成訊息附調整方式；不適用的 Security 規則標示 N/A |

## 限制

- 只有「審查者唯讀」與「PM 只能派這 5 個角色」由工具強制；其餘檔案所有權與核准 gate 靠 prompt 遵守，再以權限關卡補強程式碼寫入
- 權限關卡只涵蓋檔案編輯工具與列出的指令；`deny` 只比對指令文字，不是安全邊界（例如換個寫法就可能繞過），真正的防線是**本機不放可部署的 AWS 憑證**。`bypassPermissions` 模式下關卡無效，不要使用
- 高風險路徑是通用預設；專案的 migration 或 IaC 放在其他位置時，請在專案的 `.claude/settings.json` 補上對應路徑
- 每次交接都會重新讀取資料，token 用量高於單一 agent
- 一項工作同一時間只能由一個人、一個 session 進行；上游 v2 的 audit 依 clone 分片與 Unit 認領需要工具支援，未採用
- 工作目錄的路徑對應靠本地規則要求模型遵守（上游規則檔仍寫 `aidlc-docs/...`），偶爾寫錯位置時請 PM 搬移
- 腳本免確認執行（`quality-gates`、`date`）需要專案已接受信任對話框；未信任時 PM 改用人工判斷技術模組，QA 跑門檻會逐次要求確認

## 目錄結構

```
Personal-AI-DLC/
├── template/
│   ├── README.md                       範本說明
│   ├── agent-team/.claude/             協作交付團隊：agents/（PM + 5 角色）、aidlc-team/（protocol.md、prompts.md、VERSION）
│   └── skill/.claude/                  skills/：aidlc-v1（流程規則庫）、4 個規範 Skill（personal-team／backend-api／frontend／aws-cdk）、quality-gates（偵測與門檻腳本）；settings.json（權限關卡）
├── scripts/
│   └── apply-template.sh               把團隊套用到專案
├── INSTALL.md                          安裝、重新安裝與使用方式
│                                       （操作提示詞速查表：template/agent-team/.claude/aidlc-team/prompts.md）
├── CHANGELOG.md                        版本紀錄（版本號在 template/agent-team/.claude/aidlc-team/VERSION）
└── AGENTS.md / CLAUDE.md               AI agent 在此 repo 的工作規則
```

## Branch 規則

- `main`：只放確定採用的內容
- `trial/*`：試用專用；試用產生的 `aidlc-docs/`、根目錄 `.claude/` **不 merge 進 `main`**，試用結束刪除 branch 即可

## 慣例

- 文件、commit message 描述、PR 標題與內文使用**繁體中文**；技術名詞與識別字維持原文
- `EAC_Wiki` 一律唯讀（詳見 [`AGENTS.md`](AGENTS.md)）
- 不在本機放可部署的 AWS 憑證；部署只走 CI + OIDC

## 維護者

- [josh-giant](https://github.com/josh-giant)

## 參考

- [awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)：AI-DLC 官方實作（規則庫來源：v1.0.1）
- [AI-DLC Method Definition Paper](https://prod.d13rzhkk8cj2z0.amplifyapp.com/)：AI-DLC 方法論白皮書
- [`template/README.md`](template/README.md)：範本細節（角色工具、Personal Team 本地規則、權限關卡）
- [`UPSTREAM.md`](template/skill/.claude/skills/aidlc-v1/UPSTREAM.md)：規則庫的上游版本、授權與本地修改
