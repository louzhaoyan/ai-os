#!/usr/bin/env bash
# 拉取第三方 pstack 技能（MIT，上游 Cursor 官方插件）到 third_party/pstack/
# 上游结构若调整，按实际路径修改 SPARSE_PATH 与技能目录展开逻辑。
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/third_party/pstack"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

UPSTREAM="https://github.com/cursor/plugins.git"
SPARSE_PATH="pstack"

echo ">> 浅克隆上游（sparse: ${SPARSE_PATH}）"
git clone --depth 1 --filter=blob:none --sparse "$UPSTREAM" "$TMP/plugins" >/dev/null 2>&1
git -C "$TMP/plugins" sparse-checkout set "$SPARSE_PATH"

SRC="$TMP/plugins/$SPARSE_PATH"
[ -d "$SRC" ] || { echo "上游路径 $SPARSE_PATH 不存在，仓库结构可能已变更，请人工核对 $UPSTREAM"; exit 1; }

mkdir -p "$DEST"
# 复制所有含 SKILL.md 的技能目录，并保留 LICENSE
find "$SRC" -maxdepth 2 -name SKILL.md -exec dirname {} \; | while read -r d; do
  name="$(basename "$d")"
  rm -rf "$DEST/$name"
  cp -R "$d" "$DEST/$name"
  echo "  + $name"
done
[ -f "$SRC/references/LICENSE" ] && cp "$SRC/references/LICENSE" "$DEST/LICENSE" || \
  find "$SRC" -iname LICENSE -exec cp {} "$DEST/LICENSE" \; 2>/dev/null || true

echo ">> 完成：$(find "$DEST" -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ') 个技能已就位"
echo "   重新运行 ./install.sh 让场景包中的 pstack-* 技能生效"
