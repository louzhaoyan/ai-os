#!/usr/bin/env bash
# ai-os 环境体检：基础工具 / 已安装目标 / AI 员工目录 / 外部工具接入状态
# 只读检查，始终退出 0
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REC="$ROOT/.ai-os-installed.json"
ok=0; warn=0

line() { printf '  %-18s %s\n' "$1" "$2"; }

echo "== 基础工具 =="
for c in git python3 node; do
  if command -v "$c" >/dev/null 2>&1; then
    line "$c" "$(command -v "$c") ($("$c" --version 2>&1 | head -1))"; ok=$((ok+1))
  else
    line "$c" "未安装（安装器写安装记录需要 python3）"; warn=$((warn+1))
  fi
done

echo
echo "== 安装记录 =="
if [ -f "$REC" ]; then
  python3 -c 'import json,sys
for r in json.load(open(sys.argv[1],encoding="utf-8")):
  print("  %s  (%s, %s)" % (r.get("target"), ",".join(r.get("profiles",[])), r.get("time","")))' "$REC"
else
  echo "  暂无安装记录（尚未正式安装过）"
fi

echo
echo "== AI 员工技能目录 =="
for d in "$HOME/.agents/skills" "$HOME/.codex/skills" "$HOME/.claude/skills" "$HOME/.gemini/skills" "$HOME/.trae/skills"; do
  if [ -d "$d" ]; then
    n=$(find "$d" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
    line "$(basename "$(dirname "$d")")/$(basename "$d")" "存在，软链技能 $n 个"
  else
    line "$(basename "$(dirname "$d")")/$(basename "$d")" "不存在"
  fi
done

echo
echo "== 外部工具接入 =="
for chk in "$ROOT"/integrations/*/check.sh; do
  [ -e "$chk" ] || continue
  name="$(basename "$(dirname "$chk")")"
  out="$("$chk" 2>&1)"; code=$?
  case $code in
    0) state="✅ ${out}";;
    2) state="⏳ ${out}";;
    3) state="⏭  ${out}（缺 CLI，未选择可忽略）";;
    4) state="⚠️  ${out}（检测失败：网络或权限，勿当作未配置忽略）";;
    *) state="❓ ${out}";;
  esac
  line "$name" "$state"
done

echo
echo "汇总：基础工具就绪 ${ok}，缺失 ${warn}。配置任一集成后重新运行本脚本验证。"
