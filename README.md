# Personal-AI-DLC

**目前版本：v2.1.0**（AI-DLC：awslabs/aidlc-workflows `>=2.12.0`）・[變更紀錄](CHANGELOG.md)

Personal Team 的 **AI-DLC（AI-Driven Development Lifecycle）**：以上游 [AI-DLC v2](https://github.com/awslabs/aidlc-workflows) 為準，在上面加上 Personal Team 的規則、規範與品質門檻。

> **上游負責流程，Personal Team 負責規則。** 不修改上游檔案，客製一律用 v2 的 plugin 與獨立 Skill。

**要開始使用？看 [`INSTALL.md`](INSTALL.md)。可以說哪些話、能調整哪些設定，看 [`PROMPTS.md`](PROMPTS.md)。**

## 架構

```mermaid
flowchart TB
    USER["人員<br/>/aidlc 需求、回答問題、核准"] <--> COND["AI-DLC v2 Conductor<br/>選流程（scope）、追蹤狀態、停點"]

    subgraph UPSTREAM["上游 AI-DLC v2（aidlc config 安裝，不修改）"]
        COND --> AGENTS["14 個 agent<br/>product、architect、developer、quality、reviewer…"]
        COND --> STAGES["33 個 stage、11 種 scope"]
        COND --> HOOKS["hooks：state、audit、sensors、learning loop"]
    end

    subgraph PT["Personal-AI-DLC（本 repo）"]
        PLUGIN["personal-team plugin<br/>rules、phase rules、stage／agent contributions"]
        SKILLS["規範 Skill<br/>PTEAM／BE／FE／CDK"]
        QG["quality-gates Skill<br/>detect-modules.sh、run-quality-gates.sh"]
        PERM["settings.json 權限關卡<br/>高風險路徑 ask、本機部署 deny"]
    end

    PLUGIN -->|組合進| UPSTREAM
    AGENTS -->|讀取| SKILLS
    AGENTS -->|執行| QG

    classDef person fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef up fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef pt fill:#ede9fe,stroke:#7c3aed,color:#4c1d95
    class USER person
    class COND,AGENTS,STAGES,HOOKS up
    class PLUGIN,SKILLS,QG,PERM pt
```

| 部分 | 來源 | 內容 |
| --- | --- | --- |
| AI-DLC v2 | 上游，`aidlc config --harness claude` 安裝 | Conductor、14 個 agent、33 個 stage、11 種 scope、hooks 自動記錄 state 與 audit、sensors、learning loop |
| `personal-team` plugin | 本 repo `plugin/personal-team/` | 語言、規範、範圍控制、證據、測試先行、風險標示、單元切分、審查清單、品質門檻 |
| 規範 Skill | 本 repo `template/skill/.claude/skills/` | `personal-team-standards`、`backend-api-standards`、`frontend-standards`、`aws-cdk-standards`；AI-DLC 內外都會套用 |
| `quality-gates` Skill | 同上 | `detect-modules.sh`（偵測技術模組）、`run-quality-gates.sh`（test、lint、typecheck、build、`npm audit`、`cdk synth`、gitleaks） |
| 權限關卡 | `template/skill/.claude/settings.json` | 合併進 `aidlc config` 產生的 `.claude/settings.json` |

## personal-team plugin 做了什麼

| 檔案 | 生效範圍 | 內容 |
| --- | --- | --- |
| `memory/rules.md` | 所有 stage（寫進 `team.md`） | 繁體中文、Personal Team 規範與技術模組、範圍控制（既有問題 P-xx）、完成要有證據、測試先行、與 superpowers 共存 |
| `memory/phases/inception.md` | Inception 的 stage | 需求要寫介面與可測的驗收標準、深度預設最高 Standard、高風險標示、單元切分（預設 1 個、上限 5 個） |
| `memory/phases/construction.md` | Construction 的 stage | 資料模型與 AWS 資源變更清單、審查清單、品質門檻規則 |
| `contributions/agents/*.md` | developer、architecture-reviewer、quality agent | 開始工作前讀取規範 Skill；QA 以門檻腳本結果為準 |
| `contributions/construction/build-and-test.md` | Build and Test stage | 新增 Step 9a：執行 `run-quality-gates.sh`，未過就修正重跑，3 輪仍失敗才交給人員 |

## v1 → v2 對照

| v1（PM＋5 個角色） | v2 |
| --- | --- |
| `claude --agent pm` | `claude`，再輸入 `/aidlc <需求>` |
| PM 派工 | Conductor 依 stage 的 `lead_agent` 派給 14 個 agent |
| BA／設計師／開發者／審查者／QA | product／architect、design／developer／architecture-reviewer／quality agent |
| 依風險選核准模式（自動／標準／強化／嚴格） | 依工作選 scope（bugfix、express、feature、enterprise…）與設定（`--plan-approval`、`--guard-policy`、「之後的問題都用你的建議」），見 [`PROMPTS.md`](PROMPTS.md) 第 2、3 節 |
| `aidlc-docs/<YYMMDD>-<label>/` | `aidlc/spaces/<space>/intents/<工作>/` |
| PM 手寫 `audit.md`、`team-log.md` | hooks 自動記錄 state 與 audit |
| 回饋迴圈最多 3 輪 | v2 的 reviewer 迭代與 3-Strike 機制；品質門檻由 plugin 限制 3 輪 |
| `.claude/agents/*.md` 的 `model:` | `aidlc config models --agent <agent> --model <id>` |
| 本地規則寫在 `aidlc-v1/SKILL.md` 與 `protocol.md` | `personal-team` plugin 的 rules 與 contributions |
| 擴充預設值（Security 啟用） | 由 v2 的 devsecops agent 與 scope 決定；Personal Team 規範（PTEAM）仍一律套用 |
| 沒有學習機制 | v2 learning loop：你的修正變成候選規則，核准後才生效 |

## 目前狀態

| 項目 | 狀態 |
| --- | --- |
| `personal-team` plugin | 🔄 已撰寫，尚未在實際專案組合與執行 |
| `build-plugin.sh`、`apply-template.sh`（合併 `settings.json`） | 🔄 已撰寫，尚未實測 |
| 規範 Skill、`quality-gates` 腳本 | ✅ 沿用 v1 實測過的內容 |
| 權限關卡 | ✅ v1 已實測；🔄 待確認與 v2 的 `Edit(/**)` allow 並存時 `ask` 仍生效 |
| 模型設定（`aidlc config models`） | 🔄 待確認 `--model` 是否接受 `sonnet`／`opus` 別名 |

## 限制

- AI-DLC 引擎與 hooks 的訊息是英文；plugin 只能要求 agent 用繁體中文對話與撰寫文件
- plugin 的 contributions 只能**新增**內容，不能修改或刪除上游 stage 與 agent 的行為
- 上游大約每月一版，可能有破壞性變更；plugin 宣告 `core@>=2.12.0`，升級 AI-DLC 後要確認 `/aidlc --doctor`
- 權限關卡的 `deny` 只比對指令文字，不是安全邊界；真正的防線是**本機不放可部署的 AWS 憑證**。`bypassPermissions` 模式下關卡無效
- 高風險路徑是通用預設；專案的 migration 或 IaC 在其他路徑時，請在專案的 `.claude/settings.json` 補上

## 目錄結構

```
Personal-AI-DLC/
├── plugin/personal-team/               AI-DLC v2 plugin（版本號在 .aidlc-plugin/plugin.json）
│   ├── .aidlc-plugin/plugin.json
│   ├── memory/                         rules.md、phases/inception.md、phases/construction.md
│   └── contributions/                  agents/（3 個 agent）、construction/build-and-test.md
├── template/
│   ├── README.md                       範本說明
│   └── skill/.claude/                  skills/（4 個規範 Skill、quality-gates）、settings.json（權限關卡）
├── scripts/
│   ├── apply-template.sh               把規範 Skill 與權限關卡套用到專案
│   └── build-plugin.sh                 驗證並建置 plugin 的 Claude Code 版本
├── INSTALL.md                          安裝、更新、從 v1 升級
├── PROMPTS.md                          操作提示詞速查表
├── CHANGELOG.md                        版本紀錄
└── AGENTS.md / CLAUDE.md               AI agent 在此 repo 的工作規則
```

## Branch 規則

- `main`：只放確定採用的內容
- `trial/*`：試用專用；試用產生的 `aidlc/`、根目錄 `.claude/` **不 merge 進 `main`**，試用結束刪除 branch 即可

## 慣例

- 文件、commit message 描述、PR 標題與內文使用**繁體中文**；技術名詞與識別字維持原文
- `EAC_Wiki` 一律唯讀（詳見 [`AGENTS.md`](AGENTS.md)）
- 不在本機放可部署的 AWS 憑證；部署只走 CI + OIDC

## 維護者

- [josh-giant](https://github.com/josh-giant)

## 參考

- [awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)：AI-DLC 官方實作
- [AI-DLC Workflows 2.0 Specification](https://github.com/awslabs/aidlc-workflows/blob/main/assets/AI-DLC-Workflows-2.0-Specification.pdf)：v2 設計原則
- [Authoring a Plugin](https://github.com/awslabs/aidlc-workflows/blob/main/docs/harness-engineering/10-authoring-a-plugin.md)：plugin 格式
- [`template/README.md`](template/README.md)：規範 Skill 與權限關卡細節
