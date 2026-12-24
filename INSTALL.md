# 安裝與升級

Personal-AI-DLC v2 由三部分組成，依序安裝：

| 部分 | 內容 | 怎麼裝 |
| --- | --- | --- |
| 1. **AI-DLC v2**（上游） | `aidlc` 指令、14 個 agent、stage、hooks | 上游安裝程式 + `aidlc config` |
| 2. **規範 Skill 與權限關卡** | `.claude/skills/`（PTEAM／BE／FE／CDK、quality-gates）、`.claude/settings.json` 的 `ask`／`deny` | `scripts/apply-template.sh` |
| 3. **`personal-team` plugin** | 繁體中文、規範與品質門檻接進 v2 的流程、單元切分、測試先行 | `scripts/build-plugin.sh` 建置，再用 Claude Code 的 `/plugin` 安裝 |

- 需要：已安裝並登入的 [Claude Code](https://code.claude.com/)、Git；第 2 步合併 `settings.json` 需要 Node.js（沒有時改手動合併）
- 範本下載一次即可：Windows 放在 `C:\src\Personal-AI-DLC`，Ubuntu 放在 `~/work/Personal-AI-DLC`
- Windows 的 `apply-template.sh` 與 `build-plugin.sh` 請在 **Git Bash** 執行

---

## 1. 安裝 AI-DLC v2（每台電腦一次）

macOS、Linux、WSL：

```bash
curl -fsSL https://github.com/awslabs/aidlc-workflows/releases/latest/download/install.sh | sh
```

Windows PowerShell（一般權限的視窗，不要用系統管理員）：

```powershell
irm https://github.com/awslabs/aidlc-workflows/releases/latest/download/install.ps1 | iex
```

裝完開一個新的終端機，確認：

```bash
aidlc version
```

- 下載完後的安裝步驟（解壓 runtime）可能要好幾分鐘，畫面沒有輸出是正常的，**不要按 Ctrl+C**；完成時會顯示 `Installed AI-DLC <版本>`。公司防毒軟體掃描檔案時會更慢
- `WARN GitHub CLI attestation verification is unavailable`：沒有安裝 `gh`，改用 SHA-256 驗證，可以忽略
- `aidlc: an earlier AI-DLC command stopped before it finished, so its lock was cleared.`：前一次 `aidlc` 被中斷，留下的鎖已清除，不需處理；把中斷的指令重跑一次即可
- 想先看過腳本、或固定版本：`irm <上面的網址> -OutFile install.ps1`，看過後執行 `.\install.ps1 -Version 2.12.0`

> [!warning] 找不到 `aidlc`（`command not found`）
> 已經開著的程式不會讀到新的 PATH。單獨開的命令列視窗可以、VS Code 內建終端機不行時：用「檔案 → 結束」完全關閉 VS Code（工作管理員確認沒有殘留的 `Code.exe`），重開後**刪除舊的終端機再開新的**（VS Code 會還原舊終端機，沿用舊的 PATH）。仍然不行時，在 Git Bash 執行 `echo 'export PATH="$PATH:$LOCALAPPDATA/aidlc/bin"' >> ~/.bashrc` 後重開終端機。

## 2. 建置 personal-team plugin（每台電腦一次，範本更新後重做）

```bash
git clone https://github.com/josh-giant/Personal-AI-DLC.git /c/src/Personal-AI-DLC   # Ubuntu 改成 ~/work/Personal-AI-DLC
/c/src/Personal-AI-DLC/scripts/build-plugin.sh
```

> [!note] v2 試用期間
> v2 還在 `trial/aidlc-v2` branch、尚未 merge 進 `main` 時，先執行 `git -C /c/src/Personal-AI-DLC switch trial/aidlc-v2` 再建置。

輸出在 `plugin/personal-team/dist/claude/`（不進 git）。

## 3. 設定專案（每個專案一次，在專案目錄執行）

```bash
cd <你的專案>
aidlc config --harness claude
aidlc doctor
/c/src/Personal-AI-DLC/scripts/apply-template.sh .
```

- `aidlc config` 會建立 `aidlc/`、`.claude/`（agents、hooks、`settings.json` 等）、`.mcp.json`，並修改 `.gitignore`、`AGENTS.md`
- 結尾的 `Setup check` 顯示 `Models`、`Providers` 為 `[needs]`，問 `Fix the 2 sections that need you now?` 時回答 **`n`**：Models 未設定代表沿用啟動 Claude Code 時的模型；Providers 是給 Amazon Bedrock 用的，直接用 Claude 帳號登入時不需要
- **不想帶入上游預設的 MCP server**（`aws-mcp` 等）：改用 `aidlc config --harness claude --mcp none`
- 在 Git Bash 執行 `aidlc config` 看起來卡住時，可能是互動提問沒有顯示：Ctrl+C 後改在 PowerShell 執行 `aidlc config --harness claude --yes --mcp none`
- `apply-template.sh` 只補上缺少的 Skill 檔案，並把權限關卡合併進 `.claude/settings.json`（只新增，不刪除），同時把 Claude Code 啟動時的 AI-DLC 公告（`companyAnnouncements`）換成繁體中文；AI-DLC 之後更新 `settings.json` 時會保留這些項目
- `apply-template.sh` 要在 `aidlc config` **之後**執行；之後重跑 `aidlc config` 不會把公告改回英文

## 4. 安裝 plugin（在專案目錄啟動 Claude Code）

```bash
claude
```

在 Claude Code 裡輸入：

```text
/plugin marketplace add C:\src\Personal-AI-DLC\plugin\personal-team\dist\claude
/plugin install personal-team@personal-team-plugins
```

> [!important] 安裝範圍選 **local**
> 安裝時會問範圍，選 **Install for you, in this repo only（local scope）**：
>
> | 選項 | 寫在哪裡 | 為什麼不選／選 |
> | --- | --- | --- |
> | user scope | 使用者設定 | ❌ 你開的所有專案（包括 v1 專案）都會載入 |
> | project scope | `.claude/settings.json`（會 commit） | ❌ marketplace 是你電腦上的路徑（`C:\src\...`），協作者沒有這個路徑，裝不起來 |
> | **local scope** | `.claude/settings.local.json`（不進 git） | ✅ 只有你、只在這個專案 |
>
> 團隊每個人各自建置 plugin、各自用 local 安裝。等 plugin 改成從 GitHub 安裝後，再改用 project 讓團隊共用。已經裝在 user 範圍時，先在 `/plugin` 畫面移除再重新安裝。

啟動 Claude Code 時若出現 `N new MCP servers found in this project`：建議只勾 `context7`。`aws-mcp`、`aws-serverless`、`aws-iac`、`aws-pricing` 需要本機 AWS 憑證或可能執行 AWS 操作，與「本機不放可部署憑證、部署只走 CI + OIDC」的規則衝突，需要時再用 `/mcp` 開啟。

離開後重新啟動 `claude`：plugin 的 SessionStart hook 會把 plugin 組合進專案。確認：

```text
/aidlc plugin list
/aidlc --doctor
```

## 5. 開始使用

```text
/aidlc 新增 GET /items/:id API
```

可以說的話與設定見 [`PROMPTS.md`](PROMPTS.md)。

## 6. 提交專案設定

把 `aidlc config` 與 `apply-template.sh` 產生的檔案用 PR 帶進專案：`aidlc/`、`.claude/`、`.gitignore`、`AGENTS.md`。`aidlc/` 裡不進 git 的檔案已由 AI-DLC 的 `.gitignore` 排除。

---

## 更新

| 更新什麼 | 怎麼做 |
| --- | --- |
| AI-DLC v2 | `aidlc update`，再到各專案執行 `aidlc config --harness claude`；之後在 Claude Code 執行 `/aidlc plugin sync` |
| Personal-AI-DLC | `git -C /c/src/Personal-AI-DLC pull`，重跑 `build-plugin.sh`；在 Claude Code 執行 `/plugin marketplace update personal-team-plugins`，重新啟動 `claude` |
| 規範 Skill | 刪除專案的 `.claude/skills/{personal-team-standards,backend-api-standards,frontend-standards,aws-cdk-standards,quality-gates}` 後重跑 `apply-template.sh` |

> [!note] AI-DLC 版本
> plugin 宣告需要 AI-DLC `>=2.12.0`。上游大約每月一版，可能有破壞性變更；升級 AI-DLC 後先跑 `/aidlc --doctor` 確認 plugin 仍正常組合。

## 從 v1（PM＋5 個角色）升級

v2 不沿用 v1 的團隊與紀錄格式，也不能接續 v1 進行到一半的工作。以下在 **Git Bash** 執行，範本放在 `C:\src\Personal-AI-DLC`（Ubuntu 把 `/c/src/` 換成 `~/work/`）。

### 0. 升級前

- 進行中的 v1 工作先用 `claude --agent pm` 完成
- 專案的變更都已 commit

### 1. 準備範本、安裝 AI-DLC v2、建置 plugin（每台電腦一次）

```bash
git -C /c/src/Personal-AI-DLC switch main
git -C /c/src/Personal-AI-DLC pull
```

v2 尚未 merge 進 `main` 時，把 `main` 換成 `trial/aidlc-v2`。

依上面的[第 1 步](#1-安裝-ai-dlc-v2每台電腦一次)安裝 AI-DLC v2，開新的終端機確認 `aidlc version`，再建置 plugin：

```bash
/c/src/Personal-AI-DLC/scripts/build-plugin.sh
```

### 2. 在專案開升級用的 branch

```bash
cd <你的專案>
git switch -c chore/aidlc-v2
```

### 3. 移除 v1

```bash
rm -f .claude/agents/{pm,ba,designer,developer,reviewer,qa}.md
rm -rf .claude/aidlc-team .claude/skills/aidlc-v1
rm -rf ~/.claude/skills/aidlc-v1   # 以前裝在使用者層級時
```

- 舊的 `aidlc-docs/` 保留當作歷史紀錄，v2 不會讀取，也不會搬移；新工作記在 `aidlc/spaces/<space>/intents/`
- 規範 Skill 與 `settings.json` 的權限關卡沿用，不需要移除

### 4. 設定 v2 並套用規範

```bash
aidlc config --harness claude
aidlc doctor
/c/src/Personal-AI-DLC/scripts/apply-template.sh .
```

規範 Skill 顯示 `SKIP`（已存在）、`settings.json` 顯示 `MERGE`（啟動公告：改為繁體中文）都是正常的。

### 5. 安裝 plugin（local 範圍）

啟動 `claude`，輸入：

```text
/plugin marketplace add C:\src\Personal-AI-DLC\plugin\personal-team\dist\claude
/plugin install personal-team@personal-team-plugins
```

安裝時選 **Install for you, in this repo only（local scope）**（原因見第 4 步）；出現 MCP server 選擇時只勾 `context7`。

### 6. 重新啟動並確認

`/exit` 離開後重新啟動 `claude`，輸入：

```text
/aidlc plugin list
/aidlc --doctor
```

`plugin list` 看到 `personal-team` 已啟用，doctor 沒有 error。

### 7. 試跑小需求

```text
/aidlc bugfix 修正 <一個小問題>
```

確認：回答與文件是繁體中文、開發 agent 有先讀規範 Skill、Build and Test 有執行 `run-quality-gates.sh`。

### 8. 提交

```bash
git add -A
git status
git commit -m "chore: 升級 AI-DLC v2"
```

`git status` 應該看到 `aidlc/`、`.claude/`、`.gitignore`、`AGENTS.md` 的變更與 v1 檔案的刪除；確認沒有 `.env` 等機密檔案後再 commit，依專案流程開 PR。

- 啟動方式從 `claude --agent pm` 改成 `claude`，再輸入 `/aidlc <需求>`；不再需要 `CLAUDE_CODE_FORK_SUBAGENT=0`
- **出問題時**：`git switch -` 回到原本的 branch，v1 就恢復原狀

## v1 與 v2 專案並存

同一台電腦可以同時有 v1 與 v2 的專案：

| 項目 | 範圍 |
| --- | --- |
| `aidlc` 指令 | 每台電腦一份；`aidlc update` 會影響這台電腦上所有 v2 專案 |
| `aidlc/`、`.claude/`、工作紀錄 | 每個專案各自一份 |
| `personal-team` plugin | 裝在 local 範圍時只影響你自己的這個專案（見第 4 步） |

| | v1 專案 | v2 專案 |
| --- | --- | --- |
| 怎麼認 | 有 `.claude/agents/pm.md`、`aidlc-docs/` | 有 `aidlc/`、`.claude/tools/` |
| 啟動 | `claude --agent pm` | `claude`，再輸入 `/aidlc` |

- 同一個專案不要同時有 v1 與 v2：升級時依「從 v1 升級」刪除 v1 的檔案
- 使用者層級的 `~/.claude/skills/aidlc-v1` 請刪除；規範 Skill 與 `quality-gates` 放在使用者層級沒關係，v1 與 v2 都會用到
- 在另一個專案重新安裝 v1：先 `git -C /c/src/Personal-AI-DLC checkout v1.5.0`，套用後再 `git -C /c/src/Personal-AI-DLC switch main`

## 與 superpowers 交替使用

用 `/aidlc` 開始的工作走 AI-DLC；沒有用 `/aidlc` 時照常使用 superpowers。plugin 的規則要求 AI-DLC 工作不改用 superpowers 的流程 Skill，規範 Skill 兩邊都會套用。
