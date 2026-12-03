# 安裝與重新安裝

把 AI-DLC 協作交付團隊裝進你的專案。**不需要安裝任何程式**，只是把範本檔案複製到專案的 `.claude/` 資料夾。

- 需要：已安裝並登入的 [Claude Code](https://code.claude.com/)、Git
- 以下指令都在**專案目錄裡**執行（先 `cd` 到你的專案）
- 範本下載一次即可：Windows 放在 `C:\src\Personal-AI-DLC`，Ubuntu 放在 `~/work/Personal-AI-DLC`
- 每個專案**第一次**啟動 Claude Code 時要接受「信任這個資料夾」對話框（見 [第一次啟動](#第一次啟動接受信任對話框)）

---

## Windows（在專案目錄執行）

Windows 有兩種終端機，**指令不能混用**：

| 終端機 | 怎麼分辨 | 用哪一段 |
| --- | --- | --- |
| **Git Bash** | 提示字元是 `$`，路徑像 `/c/Users/...` | [Git Bash](#git-bash) |
| **PowerShell** | 提示字元是 `PS C:\...>` | [PowerShell](#powershell) |

> [!warning] 在 Git Bash 執行 `robocopy` 會失敗
> Git Bash 會把 `\` 吃掉、把 `/E` 轉成 `E:/`，出現「錯誤 : 無效的參數 #3 : "E:/"」。在 Git Bash 請改用下方的 `apply-template.sh`。

### Git Bash

```bash
# 首次安裝（範本只需下載一次；已下載過就改用 git -C /c/src/Personal-AI-DLC pull）
git clone https://github.com/josh-giant/Personal-AI-DLC.git /c/src/Personal-AI-DLC
/c/src/Personal-AI-DLC/scripts/apply-template.sh .

# 重新安裝／更新到最新版
git -C /c/src/Personal-AI-DLC switch main && git -C /c/src/Personal-AI-DLC pull
# settings.json 不會被覆蓋：沒有自訂過就先刪除再套用，讓新版的 allow／ask／deny 一起生效；有自訂就手動合併這三個清單
# rm .claude/settings.json
rm -rf .claude/agents .claude/aidlc-team .claude/skills/{aidlc-v1,personal-team-standards,backend-api-standards,frontend-standards,aws-cdk-standards,quality-gates}
/c/src/Personal-AI-DLC/scripts/apply-template.sh .

# 啟動
CLAUDE_CODE_FORK_SUBAGENT=0 claude --agent pm
```

舊版裝在使用者層級的 Skill：`rm -rf ~/.claude/skills/aidlc-v1`

### PowerShell

#### 首次安裝

```powershell
# 1. 下載範本（只需做一次；已下載過就改用 git -C C:\src\Personal-AI-DLC pull）
git clone https://github.com/josh-giant/Personal-AI-DLC.git C:\src\Personal-AI-DLC

# 2. 複製範本到目前的專案（只補上缺少的檔案，不覆蓋專案既有的檔案）
robocopy C:\src\Personal-AI-DLC\template\skill      . /E /XC /XN /XO /NFL /NDL /NJH /NJS
robocopy C:\src\Personal-AI-DLC\template\agent-team . /E /XC /XN /XO /NFL /NDL /NJH /NJS

# 3. 確認：應該看到 agents、aidlc-team、settings.json、skills
Get-ChildItem .claude
```

> 專案原本就有 `.claude\settings.json` 時不會被覆蓋，請手動把 `C:\src\Personal-AI-DLC\template\skill\.claude\settings.json` 的 `permissions.allow`、`ask`、`deny` 三個清單合併進去。

#### 重新安裝／更新到最新版

```powershell
# 1. 更新範本
git -C C:\src\Personal-AI-DLC switch main
git -C C:\src\Personal-AI-DLC pull

# 2. 移除專案裡的舊版（settings.json 不會被覆蓋：沒有自訂過就一併刪除，讓新版的 allow／ask／deny 生效；有自訂就手動合併）
# Remove-Item .claude\settings.json
Remove-Item -Recurse -Force .claude\agents, .claude\aidlc-team, .claude\skills\aidlc-v1, .claude\skills\personal-team-standards, .claude\skills\backend-api-standards, .claude\skills\frontend-standards, .claude\skills\aws-cdk-standards, .claude\skills\quality-gates -ErrorAction SilentlyContinue

# 3. 重新複製
robocopy C:\src\Personal-AI-DLC\template\skill      . /E /XC /XN /XO /NFL /NDL /NJH /NJS
robocopy C:\src\Personal-AI-DLC\template\agent-team . /E /XC /XN /XO /NFL /NDL /NJH /NJS
```

> 曾照舊版說明把 Skill 裝在使用者層級的，請一併移除，避免出現兩個同名 Skill：
> `Remove-Item -Recurse -Force "$env:USERPROFILE\.claude\skills\aidlc-v1" -ErrorAction SilentlyContinue`

#### 啟動

```powershell
$env:CLAUDE_CODE_FORK_SUBAGENT = "0"; claude --agent pm
```

---

## Ubuntu（在專案目錄執行）

### 首次安裝

```bash
# 下載範本（只需做一次；已下載過就改用 git -C ~/work/Personal-AI-DLC pull）
git clone https://github.com/josh-giant/Personal-AI-DLC.git ~/work/Personal-AI-DLC

# 套用到目前的專案
~/work/Personal-AI-DLC/scripts/apply-template.sh .
```

### 重新安裝／更新到最新版

```bash
git -C ~/work/Personal-AI-DLC switch main && git -C ~/work/Personal-AI-DLC pull
# settings.json 不會被覆蓋：沒有自訂過就先刪除再套用，讓新版的 allow／ask／deny 一起生效；有自訂就手動合併這三個清單
# rm .claude/settings.json
rm -rf .claude/agents .claude/aidlc-team .claude/skills/{aidlc-v1,personal-team-standards,backend-api-standards,frontend-standards,aws-cdk-standards,quality-gates}
~/work/Personal-AI-DLC/scripts/apply-template.sh .
```

舊版裝在使用者層級的 Skill：`rm -rf ~/.claude/skills/aidlc-v1`

### 啟動

```bash
CLAUDE_CODE_FORK_SUBAGENT=0 claude --agent pm
```

---

## 啟動後怎麼用

> [!note] 啟動指令的意思
> - `claude --agent pm`：以 `pm` agent（`.claude/agents/pm.md`）當主 session 啟動，你直接和 PM 對話，由 PM 派工給其他角色；只打 `claude` 是一般的 Claude，不會派工
> - `CLAUDE_CODE_FORK_SUBAGENT=0`：關閉 fork subagent，讓 PM 派工後**等角色做完、拿到回報**才往下；沒設時 PM 可能沒等角色完成就繼續
> - Git Bash／Ubuntu 的 `變數=值 指令` 只對這一次指令有效；PowerShell 的 `$env:變數 = "值"; 指令` 會在**這個 PowerShell 視窗**內持續有效，關掉視窗才消失

完整的可用指令與設定（核准模式、風險等級、擴充規則、TDD 等）見 [操作提示詞速查表](template/agent-team/.claude/aidlc-team/prompts.md)；套用到專案後也在 `.claude/aidlc-team/prompts.md`，或直接問 PM「有哪些指令」。

輸入需求，例如「建立一個 hello.js，執行後印出 Hello」。

| 情況 | 你要做的 |
| --- | --- |
| PM 請你回答問題 | 打開它說的問題檔，在每題 `[Answer]:` 後填選項字母，存檔後回覆「完成」 |
| 階段完成、停下等核准 | 沒問題回「繼續」；要修改就直接說明 |
| 想知道做到哪 | 問「進度？」 |
| 覺得停下來太多／太少 | PM 會依風險自動選模式（低風險只在最終交付停）；要覆寫就說「用自動模式」「用標準模式」「用強化模式」或「用嚴格模式」 |
| 寫高風險檔案時跳出權限確認（migration、`infra/`、`cdk/`、`auth/` 等） | 確認內容後按「允許」（對話中的「核准」不等於寫檔權限）；一般程式碼不會詢問 |
| 中斷後要繼續 | 重新啟動（Git Bash／Ubuntu：`CLAUDE_CODE_FORK_SUBAGENT=0 claude --agent pm`；PowerShell 見上方「啟動」），說「從上次繼續」；PM 依 `aidlc-docs/.active` 接續那項工作 |
| 要同時做另一項工作 | 「開新工作：<需求>」；之後用「列出工作」「切換到 ○○」在工作之間切換（切換前先 commit） |

## 第一次啟動：接受信任對話框

每個專案**第一次**在該專案啟動 Claude Code 時，會出現「是否信任這個資料夾」的對話框，請選擇信任。之後 `.claude/settings.json` 的 `allow` 規則才會生效，偵測與品質門檻腳本（`quality-gates`）才能免確認執行；沒有信任時，PM 會改用人工判斷，QA 跑門檻時會一直要求確認。

## 確認裝好了

- PM 的第一則回覆是**繁體中文**的歡迎訊息，說明偵測到的技術模組；輸入需求後開始派工（既有專案先由設計師做逆向工程，再由 BA 做需求分析）
- 專案的 `.claude/` 有 `agents`、`aidlc-team`、`settings.json`、`skills` 四項
- 輸入第一個需求後，出現 `aidlc-docs/<YYMMDD>-<label>/`（這項工作的紀錄）與 `aidlc-docs/.active`、`.gitignore`、`.gitattributes`
- 版本：歡迎訊息第一行顯示「Personal-AI-DLC v…」，或查看 `.claude/aidlc-team/VERSION`；和 Personal-AI-DLC repo 的 [`CHANGELOG.md`](CHANGELOG.md) 最新版本不同時，照上方「重新安裝」更新

## 舊專案導入

已經有程式碼的專案，套用範本後**先確認專案目前的品質基準**再開始第一個需求。PM 要等品質門檻全部通過才交付；專案原本就有失敗的測試、lint 錯誤或 `npm audit` 高風險弱點時，第一個需求會一直被退回開發者，即使問題和需求無關。

### 1. 開 branch、安裝套件

```bash
git switch -c chore/aidlc-setup
npm ci
```

- 沒有 `node_modules` 時，品質門檻會把整個子專案標 N/A，等於沒檢查；monorepo 的每個子專案都要安裝
- 接著依上方步驟套用範本，第一次啟動時接受信任對話框

### 2. 先跑一次品質門檻

用一般的 `claude`（**不要**加 `--agent pm`）啟動，說「偵測這個專案的技術模組，然後跑品質門檻」。

| 結果 | 處理 |
| --- | --- |
| 全部 PASS 或 N/A | 進下一步 |
| 有 FAIL（既有測試失敗、lint 錯誤、弱點） | 先修好；暫時不修的，在專案 `AGENTS.md` 註明為已知問題，否則 PM 每次都會卡住 |
| `cdk synth` 因 AWS 查詢或憑證失敗 | 環境限制，QA 會標 N/A，不影響交付 |
| 技術模組偵測不對 | 在下一步的 `AGENTS.md` 寫清楚 |

### 3. 在專案 `AGENTS.md` 寫專案設定（建議）

沒有這個檔案就新建。PM 以這裡的聲明優先於自動偵測：

```markdown
## AI-DLC 專案設定
- 本專案：後端 Fastify（`api/`）、前端 Vue 3（`web/`）、CDK（`infra/`）
- 高風險：`src/billing/`、`api/src/auth/`
- 測試指令：`npm test`（在各子專案目錄執行）
```

migration 或 IaC 不在 `migrations/`、`infra/`、`cdk/` 等預設路徑時，把實際路徑補進 `.claude/settings.json` 的 `ask`，寫入前才會跳出確認。

### 4. 第一個需求挑小的、低風險的

啟動 PM，先確認歡迎訊息中的技術模組正確，再給小需求，例如「幫 GET /health 補整合測試」。

既有專案第一次跑流程時，PM 會**先派設計師做逆向工程**，產出 `aidlc-docs/_shared/reverse-engineering/`（架構、元件清單等）：

- 比較花時間與 token，但只做一次；之後的需求都沿用這份分析，程式碼變動很大、分析過時時才會重做
- 交付前看一下分析是否正確；理解錯了，之後每個需求都會跟著錯，直接告訴 PM 哪裡要修正

### 5. `aidlc-docs/` 的保存

- 每項工作有自己的目錄 `aidlc-docs/<YYMMDD>-<label>/`，逆向工程在 `aidlc-docs/_shared/`，全部 commit 進 git；PR 中預設折疊（`aidlc-docs/.gitattributes`）
- `aidlc-docs/.active`（目前在做哪一項）不進 git，PM 會建立 `aidlc-docs/.gitignore` 排除它
- 開始新的一項工作：對 PM 說「開新工作：<需求>」，不需要改名備份
- 從 v1.2.0 以前升級：舊的單一 `aidlc-docs/` 會在 PM 啟動時提議搬到 `aidlc-docs/<日期>-legacy/` 與 `_shared/`，同意即可

## 平常開發也套用規範（選擇性）

規範是獨立的 Skill，套用到專案後，**平常直接用 Claude Code（不經 PM）開發時也會自動載入**。想讓沒有套用 AI-DLC 的專案也適用，把規範 Skill 複製到使用者層級。

> [!note] 使用者層級與專案層級二擇一
> 兩邊都有時會出現兩個同名 Skill（上方「重新安裝」要移除舊版使用者層級 Skill 也是這個原因）。建議：有套用 AI-DLC 的專案用專案層級；只有沒套用的專案需要時才複製到使用者層級，並在更新範本時一起更新，避免兩邊版本不一致。

```bash
# Git Bash（Windows）
cp -r /c/src/Personal-AI-DLC/template/skill/.claude/skills/{personal-team-standards,backend-api-standards,frontend-standards,aws-cdk-standards,quality-gates} ~/.claude/skills/

# Ubuntu
cp -r ~/work/Personal-AI-DLC/template/skill/.claude/skills/{personal-team-standards,backend-api-standards,frontend-standards,aws-cdk-standards,quality-gates} ~/.claude/skills/
```

```powershell
# PowerShell
$src = "C:\src\Personal-AI-DLC\template\skill\.claude\skills"
New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\skills" | Out-Null
"personal-team-standards","backend-api-standards","frontend-standards","aws-cdk-standards","quality-gates" | ForEach-Object { Copy-Item -Recurse -Force "$src\$_" "$env:USERPROFILE\.claude\skills\" }
```

## 與 superpowers 交替使用

兩者用啟動方式區分，可以在同一個專案交替使用：

| 想用 | 啟動 | 說明 |
| --- | --- | --- |
| superpowers（快速完成、debug、探索） | `claude` | `aidlc-v1` 只有輸入 `/aidlc-v1` 才會啟動，PM 與角色不會出現；規範 Skill 與權限關卡照常生效 |
| AI-DLC（API 契約、migration、IAM 等高風險或要留紀錄的變更） | `claude --agent pm`（加上 `CLAUDE_CODE_FORK_SUBAGENT=0`） | superpowers 仍會載入（plugin 是使用者層級），PM 依 `pm.md` 規則不使用它的流程 Skill，照 AI-DLC 派工 |

- 兩邊的檔案不重疊：superpowers 寫 `docs/superpowers/`、`.worktrees/`，AI-DLC 寫 `aidlc-docs/`
- 不要在同一個 session 混用兩套流程
- AI-DLC 有未完成的工作時改用 superpowers，下次啟動 PM 會依 `aidlc-docs/.active` 接續那項工作；不要接續就說「開新工作：<需求>」或「這項工作完成」
- 用 superpowers 大幅修改程式碼後再用 AI-DLC：跟 PM 說「程式碼有大改，先更新逆向工程」
- 想讓 AI-DLC 接手 superpowers 的設計：需求附上路徑，例如「依 `docs/superpowers/specs/xxx-design.md` 實作」
- 用 PM 時如果它開始 brainstorming 或寫 superpowers 計畫，而不是派 BA：說「照 AI-DLC 流程派工」，並回報這個情況

## 常見問題

| 問題 | 解法 |
| --- | --- |
| 輸入需求後是一般 Claude 在回答，沒有派工 | 沒有用 `claude --agent pm` 啟動 |
| PM 派工後沒等角色完成就往下 | 啟動前沒設 `CLAUDE_CODE_FORK_SUBAGENT=0` |
| 執行 `robocopy` 出現「無效的參數 #3 : "E:/"」 | 你在 Git Bash 執行了 PowerShell 指令，改用 Git Bash 段落的 `apply-template.sh`，或改開 PowerShell |
| PM 說找不到規則庫 | `.claude\skills\aidlc-v1` 不存在，重新執行安裝步驟 |
| 一啟動就接著舊的需求做 | `aidlc-docs/.active` 指向那項工作；說「開新工作：<需求>」或「這項工作完成」 |
