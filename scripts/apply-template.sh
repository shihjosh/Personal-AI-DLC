#!/usr/bin/env bash
# 把 Personal Team 的規範 Skill 與權限關卡套用到目標專案（AI-DLC v2 本身由 aidlc config 安裝）。
#   apply-template.sh <目標專案目錄>
# 會建立或更新：
#   .claude/skills/（4 個規範 Skill + quality-gates）：已存在的檔案一律跳過，不覆蓋
#   .claude/settings.json：把範本的 permissions.allow／ask／deny 合併進去（只新增缺少的項目，不刪除）；
#     啟動公告（companyAnnouncements）沒有設定或仍是 AI-DLC 的英文預設時，換成繁體中文版
set -euo pipefail

[ $# -eq 1 ] || { echo "用法: apply-template.sh <目標專案目錄>" >&2; exit 2; }
target="$(cd "$1" && pwd)"

case "$target" in
  */EAC_Wiki|*/EAC_Wiki/*) echo "拒絕：EAC_Wiki 為唯讀" >&2; exit 1 ;;
esac

src="$(cd "$(dirname "$0")/../template/skill" && pwd)"
template_settings="$src/.claude/settings.json"

copied=0 skipped=0
while IFS= read -r -d '' file; do
  rel=${file#"$src"/}
  [ "$rel" = ".claude/settings.json" ] && continue   # 另外合併
  dest="$target/$rel"
  if [ -e "$dest" ]; then
    echo "SKIP  $rel（已存在）"
    skipped=$((skipped + 1))
  else
    mkdir -p "$(dirname "$dest")"
    cp "$file" "$dest"
    echo "COPY  $rel"
    copied=$((copied + 1))
  fi
done < <(find "$src" -type f -print0)

settings="$target/.claude/settings.json"
if [ ! -e "$settings" ]; then
  mkdir -p "$target/.claude"
  cp "$template_settings" "$settings"
  echo "COPY  .claude/settings.json"
elif command -v node >/dev/null 2>&1; then
  node - "$settings" "$template_settings" <<'NODE'
const fs = require("fs");
const [settingsPath, templatePath] = process.argv.slice(2);
const current = JSON.parse(fs.readFileSync(settingsPath, "utf8"));
const template = JSON.parse(fs.readFileSync(templatePath, "utf8"));
current.permissions = current.permissions || {};
let added = 0;
for (const key of ["allow", "ask", "deny"]) {
  const list = current.permissions[key] || [];
  for (const entry of template.permissions[key] || []) {
    if (!list.includes(entry)) { list.push(entry); added++; }
  }
  current.permissions[key] = list;
}
// 啟動公告：沒有設定，或仍是 AI-DLC 預設的英文版時，換成範本的繁體中文版；自訂過的不動
const shipped = (a) => Array.isArray(a) && typeof a[0] === "string" && a[0].startsWith("# AI-DLC - AI-Driven Development Life Cycle");
let announcement = "保留";
if (template.companyAnnouncements && (current.companyAnnouncements === undefined || shipped(current.companyAnnouncements))) {
  current.companyAnnouncements = template.companyAnnouncements;
  announcement = "改為繁體中文";
}
fs.writeFileSync(settingsPath, JSON.stringify(current, null, 2) + "\n");
console.log(`MERGE .claude/settings.json（新增 ${added} 個權限項目；啟動公告：${announcement}）`);
NODE
else
  echo "WARN  找不到 node，無法自動合併 .claude/settings.json；請手動把 $template_settings 的 permissions.allow／ask／deny 加進去" >&2
fi

echo "完成：複製 $copied 個、跳過 $skipped 個"
