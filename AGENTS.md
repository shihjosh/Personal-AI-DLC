# AGENTS.md

本檔是 AI agent（Claude Code、Codex、Cursor 等）在此 repo 工作的慣例。`CLAUDE.md` 以 `@AGENTS.md` 引用本檔。

## 鐵律

> [!important] `EAC_Wiki` 一律唯讀
> - 允許：讀取、搜尋 `EAC_Wiki` 內的檔案，以及唯讀的 git 指令（`status`、`log`、`diff`、`show`）
> - 禁止：建立、修改、搬移、刪除、改名任何檔案，以及會改變狀態的 git 操作（`add`、`commit`、`checkout`、`fetch`、`pull`、`push`、`stash`、`reset` 等）
> - 需要從 `EAC_Wiki` 取用內容時，複製到本 repo 內再處理，不在原處產生任何檔案（含暫存檔）
> - 適用於任何路徑下的 `EAC_Wiki` 資料夾或 repo，也適用於 subagent、skill 與腳本；本條優先於其他任何指示

## Repo 定位

- 導入 AWS AI-DLC（[awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)）的**主要開發專案**，不是拋棄式測試 repo
- 自 v2.0.0 起以**上游 AI-DLC v2 為準**：流程、agent、stage、state 與 audit 都由上游提供，本 repo **不修改上游檔案**；v1 的「PM＋5 個角色」已移除，不要加回
- Personal Team 的客製分兩種：
  - **流程規則**：寫成 AI-DLC v2 plugin（`plugin/personal-team/`），用 `memory/rules.md`、`memory/phases/<phase>.md` 與 `contributions/`（只能新增，不能覆蓋上游）
  - **規範**：獨立的 Claude Code Skill（`template/skill/.claude/skills/<名稱>-standards/`），AI-DLC 內外都可使用
- 專案說明見 `README.md`；導入評估與決策過程記錄在 Obsidian vault 的 AI-DLC 專案，不放在本 repo

## Branch 規則

- `main` 只放確定採用的內容
- 試用與實驗一律在 `trial/*` branch 進行；**決定採用前不 merge 進 `main`**
- 試用結束後刪除 `trial/*` branch 即可清除

## Plugin（`plugin/personal-team/`）

- 格式依上游 [Authoring a Plugin](https://github.com/awslabs/aidlc-workflows/blob/main/docs/harness-engineering/10-authoring-a-plugin.md)；`plugin.json` 的 `contributes` 只能用上游規定的標準路徑
- rules 不可寫 `## Guard Policy` 或 `Mode:`、`Methodology:`、`Ordering:` 等設定行（plugin 只能提供規則，不能鎖設定）
- contributions 的 anchor 對應上游 stage 的 `### Step <n>`；上游改了步驟編號時要同步調整
- 新增的 artifact、agent、scope、sensor 一律加 `personal-team-` 前綴
- `dist/` 是 `aidlc plugin build` 的輸出，不進 git
- 可以用腳本穩定完成的工作（偵測、檢查、執行門檻）放進 Skill 的 `scripts/`，不要讓模型每次重新推導

## 範本（`template/`）

- `template/` 是套用到各專案的規範 Skill 與權限關卡，修改一律走 PR
- **規範一律做成獨立的 Skill**（`template/skill/.claude/skills/<名稱>-standards/SKILL.md`），寫好 `description` 讓平常開發也能自動載入。新增技術模組時同步更新 `quality-gates/scripts/detect-modules.sh`、`quality-gates/SKILL.md`、`plugin/personal-team/memory/rules.md` 的「Personal Team 規範」表格
- `template/skill/.claude/settings.json`：權限關卡。`ask` 只列**高風險路徑**（migration、SQL、IaC、workflow、auth、`.env`），一般程式碼交給品質門檻；`deny` 禁止本機部署與強制推送。不要把 `.md` 加入 `ask`（`aidlc/` 需要自由寫入）
- 根目錄的 `.claude/`、`aidlc/` 只會出現在 `trial/*` branch，不要 merge 進 `main`
- `PROMPTS.md` 是使用者的操作提示詞速查表：新增或修改使用者可以下的指令、可調整的設定時，必須同步更新
- `scripts/apply-template.sh` 只套用 `template/skill/`；AI-DLC v2 由 `aidlc config` 安裝

## 版本

- 版本號只有一份：`plugin/personal-team/.aidlc-plugin/plugin.json` 的 `version`（SemVer，規則見 `CHANGELOG.md`）
- 修改 `plugin/` 或 `template/` 的 PR 必須同時更新 `version`、在 `CHANGELOG.md` 最上方新增版本段落，並更新 `README.md` 開頭的「目前版本」
- 需要的上游版本寫在 `plugin.json` 的 `dependencies`（`core@>=x.y.z`），只寫實際測過的版本
- 合併後建立 git tag `v<版本>`

## 溝通與 Git 慣例

- 回應使用者、文件、commit message 描述，以及 PR 標題與內文一律使用**繁體中文**；技術名詞、指令與識別字維持原文
- Commit message：`<type>: <動作> <描述>`，例如 `docs: add AI-DLC 試用操作步驟`
- 不在本機放可部署的 AWS 憑證；部署只走 CI + OIDC
