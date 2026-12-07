#!/usr/bin/env bash
# 拉取第三方 pstack 技能（MIT，上游 cursor/plugins 的 pstack 插件）到 third_party/pstack/
# 上游布局：pstack/skills/<技能名>/SKILL.md，LICENSE 在 pstack/LICENSE。
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/third_party/pstack"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

UPSTREAM="https://github.com/cursor/plugins.git"
SPARSE_PATH="pstack"

echo ">> 浅克隆上游（sparse: ${SPARSE_PATH}）"
git clone --depth 1 --filter=blob:none --sparse "$UPSTREAM" "$TMP/plugins"
git -C "$TMP/plugins" sparse-checkout set "$SPARSE_PATH"

SRC="$TMP/plugins/$SPARSE_PATH"
SKILLS="$SRC/skills"
[ -d "$SKILLS" ] || { echo "上游路径 $SPARSE_PATH/skills 不存在，仓库结构可能已变更，请人工核对 $UPSTREAM"; exit 1; }

mkdir -p "$DEST"
n=0
for d in "$SKILLS"/*/; do
  [ -f "$d/SKILL.md" ] || continue
  name="$(basename "$d")"
  rm -rf "$DEST/$name"
  cp -R "$d" "$DEST/$name"
  echo "  + $name"
  n=$((n+1))
done
[ "$n" -gt 0 ] || { echo "未拉到任何技能，上游结构可能已变更"; exit 1; }

[ -f "$SRC/LICENSE" ] && cp "$SRC/LICENSE" "$DEST/LICENSE"
echo ">> 完成：${n} 个技能已就位（${DEST}）"
echo "   重新运行 ./install.sh（或 --profile coding,bug）让 pstack 技能生效"
