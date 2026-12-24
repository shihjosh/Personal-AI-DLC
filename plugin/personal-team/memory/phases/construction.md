## 設計產物

- 有資料變更時，功能設計要列出資料表、欄位、索引與 migration（含 down migration 與既有資料的影響）
- 有基礎設施變更時，基礎設施設計要列出 AWS 資源的新增／修改／取代／刪除清單、IAM 權限、網路與安全群組、成本變化
- 有狀態資源的 `RemovalPolicy` 必須是 `RETAIN` 或 `SNAPSHOT`；不是時標示高風險

## 程式碼審查

審查以這次的變更為範圍，另外檢查呼叫端與同類問題，依下列項目判定：

- 已啟用模組的規範 Skill（PTEAM、BE、FE、CDK），違反即為 blocking
- 信任邊界：輸入驗證、授權檢查、輸出編碼
- 並行與交易：競態、重複送出、交易範圍
- 資料存取：N+1 查詢、缺少索引、未分頁的大量查詢
- 資源與韌性：逾時、重試、連線與檔案是否釋放
- 測試：新行為有測試、修正的 bug 有回歸測試
- 範圍外的既有問題列為 P-xx，不算 blocking

## 品質門檻（Build and Test）

- 在專案根目錄執行 `bash .claude/skills/quality-gates/scripts/run-quality-gates.sh .`（Skill 裝在使用者層級時改用 `~/.claude/skills/...`），以腳本結果為準
- 腳本依專案設定執行 test、lint、typecheck、build、`npm audit`、`cdk synth`、gitleaks；專案沒設定的項目標 `N/A（專案未設定）`
- 腳本沒涵蓋的項目要補上：介面契約（實際回應符合 schema）、逐條驗收標準、後端 API 實際打路由的整合測試（成功、驗證失敗、未授權、找不到）
- `cdk synth` 因需要 AWS 查詢或憑證而失敗時，標 `N/A（環境限制）` 並註明原因，不設定憑證；`cdk diff` 由 CI（OIDC 唯讀角色）在 PR 上執行
- 任一門檻失敗就修正後重跑；不得為了通過而修改設定、刪除測試或跳過檢查
