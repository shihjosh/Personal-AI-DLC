---
target: build-and-test
plugin: personal-team
fragments:
  - anchor: after-step:9
    order: 100
---

## fragment: after-step:9

### Step 9a (personal-team): 執行品質門檻腳本

1. 在專案根目錄執行 `bash .claude/skills/quality-gates/scripts/run-quality-gates.sh .`（Skill 裝在使用者層級時改用 `bash ~/.claude/skills/quality-gates/scripts/run-quality-gates.sh .`）
2. 把腳本輸出的每個門檻（子專案、項目、結果）整理成「品質門檻」表格，寫進 Build and Test 的結果文件；腳本標 N/A 的項目照實記錄原因
3. 補上腳本沒涵蓋的項目：介面契約（實際回應符合 schema）、逐條驗收標準的驗證指令與結果
4. 任一門檻失敗：回到 Code Generation 修正後重跑本步驟，不送到使用者面前請求核准；修正 3 輪仍失敗時停下，把失敗清單交給使用者決定
5. 找不到腳本時告訴使用者用 Personal-AI-DLC 的 `scripts/apply-template.sh` 安裝，不要改用自己推導的指令清單充當門檻結果
