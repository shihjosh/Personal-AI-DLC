# Personal Team 範本（規範 Skill 與權限關卡）

用 `scripts/apply-template.sh <專案目錄>` 把規範 Skill 與權限關卡套用到專案。AI-DLC v2 本身由 `aidlc config --harness claude` 安裝，Personal Team 的流程規則在 `plugin/personal-team/`（見根目錄 `README.md`）。

## 內容

```
template/
└── skill/.claude/
    ├── settings.json                        權限關卡與繁體中文的啟動公告（合併進專案的 .claude/settings.json）
    └── skills/
        ├── personal-team-standards/         Personal Team 規範 PTEAM-01～07（一律套用）
        ├── backend-api-standards/           後端 API 規範 BE-01～08
        ├── frontend-standards/              前端規範 FE-01～08（Vue 2／3）
        ├── aws-cdk-standards/               AWS CDK 規範 CDK-01～08
        └── quality-gates/                   scripts/detect-modules.sh、scripts/run-quality-gates.sh
```

## 規範 Skill 與技術模組

規範都是**獨立的 Skill**：在 AI-DLC v2 流程中由 `personal-team` plugin 要求 developer、reviewer、quality agent 讀取，**平常直接用 Claude Code 開發時也會依 description 自動載入**。

| Skill | 內容 | 何時套用 |
| --- | --- | --- |
| `personal-team-standards` | PTEAM-01～07 | 一律 |
| `backend-api-standards` | BE-01～08 | 偵測到後端 API（`fastify`、`express`、`@nestjs/core` 等） |
| `frontend-standards` | FE-01～08（Vue 2／3；React 等其他框架只套用通用部分） | 偵測到前端（`vue` 依版本判定 2／3、`react` 等） |
| `aws-cdk-standards` | CDK-01～08 | 偵測到 `cdk.json` 或 `aws-cdk-lib` |
| `quality-gates` | `detect-modules.sh`（偵測技術模組）、`run-quality-gates.sh`（依專案跑 test、lint、typecheck、build、npm audit、cdk synth、gitleaks） | developer agent 偵測模組、Build and Test 跑門檻時執行；平常也可以請 Claude「跑品質門檻」 |

- monorepo 依子目錄分別偵測；專案 `AGENTS.md` 的聲明優先
- 腳本只讀取專案、執行已設定的工具，不安裝套件、不修改檔案、不部署
- 想讓所有專案都套用規範（不只 AI-DLC 專案）：把這些 Skill 資料夾複製到 `~/.claude/skills/`

## 權限關卡

`.claude/settings.json`：

| 規則 | 內容 |
| --- | --- |
| `ask`（寫入前一定確認，`acceptEdits` 也一樣） | `**/migrations/**`、`**/migration/**`、`**/*.sql`、`**/infra/**`、`**/cdk/**`、`**/cdk.json`、`**/*-stack.ts`、`**/*Stack.ts`、`**/*.stack.ts`、`**/.github/workflows/**`、`**/auth/**`、`**/.env*` |
| `deny`（直接拒絕） | `cdk deploy`、`cdk destroy`、`sam deploy`、`aws cloudformation deploy`、`aws cloudformation delete-stack`、`git push --force`／`-f`（含 `npx` 形式） |
| 一般程式碼 | 不詢問，交給品質門檻與審查者 |

- `apply-template.sh` 會把這三個清單合併進 `aidlc config` 產生的 `.claude/settings.json`（只新增缺少的項目；沒有 Node.js 時改手動合併）；AI-DLC 更新 `settings.json` 時會保留這些項目
- 專案的 migration 或 IaC 在其他路徑時，在專案的 `settings.json` 補上
- `allow` 只放唯讀或低風險的指令（偵測與門檻腳本、`date`）；不要把高風險路徑或部署指令加進 `allow`（`allow` 也蓋不過 `ask`；路徑規則只認 `Edit(path)`，`Write(path)` 不會生效）
- `deny` 只比對指令文字，不是安全邊界；真正的防線是本機不放可部署的 AWS 憑證。`bypassPermissions` 模式下規則無效
- 不要把 `.md` 加入 `ask`，`aidlc/` 需要自由寫入
- v2 的 `settings.json` 會 allow `Edit(/**)`；Claude Code 的 `ask` 優先於 `allow`，高風險路徑仍會詢問（待實測確認）

實測（2026-11-26）：`acceptEdits` 模式下 `src/app.js` 直接寫入；`infra/lib/api-stack.ts`、`db/migrations/001.sql` 被擋下要求確認；`cdk deploy --all` 被拒絕。

## 更新範本

1. 在 `Personal-AI-DLC` 從最新 `main` 開 `trial/*` branch 修改，在拋棄式專案套用後用 `/aidlc` 跑一次小需求，再開 PR
2. merge 後，到各專案刪除範本管理的 Skill（見 `INSTALL.md`「更新」）後重跑 `apply-template.sh`，以 PR 帶入
