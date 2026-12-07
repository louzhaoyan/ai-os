#!/usr/bin/env bash
# ai-os installer — 把场景包技能软链到各 AI 员工的技能目录
# 用法见 ./install.sh --help
set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"
REC="$ROOT/.ai-os-installed.json"

PROFILES=""
TARGETS=()
CREATE=0
DRY=0
UNINSTALL=0

usage() {
  cat <<EOF
ai-os 安装器
用法:
  ./install.sh                          交互式选择场景包，自动探测 AI 员工目录
  ./install.sh --profile coding,bug     非交互指定场景包
  ./install.sh --all                    安装全部场景包
  ./install.sh --target DIR             只安装到指定技能目录（可多次）
  ./install.sh --create                 目标目录不存在时自动创建
  ./install.sh --dry-run                只打印将执行的动作
  ./install.sh --uninstall              移除由本仓库创建的软链（默认按安装记录清理）
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --profile) PROFILES="$2"; shift 2;;
    --all) PROFILES="all"; shift;;
    --target) TARGETS+=("$2"); shift 2;;
    --create) CREATE=1; shift;;
    --dry-run) DRY=1; shift;;
    --uninstall) UNINSTALL=1; shift;;
    -h|--help) usage; exit 0;;
    *) echo "未知参数: $1" >&2; usage; exit 1;;
  esac
done

# ---------- 探测 AI 员工技能目录 ----------
detect_targets() {
  local homes=(
    "$HOME/.agents/skills"
    "$HOME/.codex/skills"
    "$HOME/.claude/skills"
    "$HOME/.gemini/skills"
    "$HOME/.trae/skills"
  )
  local found=()
  for d in "${homes[@]}"; do
    [ -d "$d" ] && found+=("$d")
  done
  [ ${#found[@]} -gt 0 ] && printf '%s\n' "${found[@]}"
}

# ---------- 安装记录（JSON，由 python3 维护） ----------
record_targets() { python3 -c 'import json,sys
try:
    for r in json.load(open(sys.argv[1],encoding="utf-8")): print(r["target"])
except Exception: pass' "$REC" 2>/dev/null; }

record_install() {
  # $1=逗号分隔的profiles 其余=target
  python3 - "$REC" "$@" <<'PY'
import json, os, sys
path, profiles, *targets = sys.argv[1:]
import time
now = time.strftime('%Y-%m-%d %H:%M:%S %z')
data = []
if os.path.exists(path):
    try: data = json.load(open(path, encoding='utf-8'))
    except Exception: data = []
idx = {r.get('target'): i for i, r in enumerate(data) if isinstance(r, dict)}
for t in targets:
    rec = {'target': t, 'profiles': [p for p in profiles.split(',') if p], 'time': now}
    if t in idx: data[idx[t]].update(rec)
    else: data.append(rec)
json.dump(data, open(path, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
PY
}

record_forget() {
  # 其余参数=要从记录移除的target
  [ $# -gt 0 ] || return 0
  python3 - "$REC" "$@" <<'PY'
import json, os, sys
path, *targets = sys.argv[1:]
if not os.path.exists(path): sys.exit(0)
try: data = json.load(open(path, encoding='utf-8'))
except Exception: sys.exit(0)
ts = set(targets)
data = [r for r in data if r.get('target') not in ts]
json.dump(data, open(path, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
PY
}

# ---------- 解析 bundle yaml：取 skills: 与 integrations: 下的列表项 ----------
parse_list() {
  awk -v sec="$2" '
    /^[a-z_]+:/ { insec=($1==sec":") }
    insec && /^[[:space:]]*-[[:space:]]*/ {
      line=$0; sub(/^[[:space:]]*-[[:space:]]*/,"",line); sub(/#.*/,"",line);
      gsub(/[[:space:]]+$/,"",line);
      if (line!="") print line
    }
  ' "$1"
}

resolve_skill_dir() {
  local n="$1"
  if [ "$n" = "onboarding" ] && [ -f "$ROOT/onboarding/SKILL.md" ]; then echo "$ROOT/onboarding"; return 0; fi
  for base in "$ROOT/skills" "$ROOT/third_party/pstack"; do
    if [ -d "$base/$n" ] && [ -f "$base/$n/SKILL.md" ]; then echo "$base/$n"; return 0; fi
  done
  return 1
}

run() { if [ "$DRY" = 1 ]; then echo "  [dry] $*"; else eval "$*"; fi; }

# ---------- 卸载 ----------
if [ "$UNINSTALL" = 1 ]; then
  if [ ${#TARGETS[@]} -eq 0 ]; then
    while IFS= read -r line; do [ -n "$line" ] && TARGETS+=("$line"); done < <(record_targets)
  fi
  if [ ${#TARGETS[@]} -eq 0 ]; then
    while IFS= read -r line; do [ -n "$line" ] && TARGETS+=("$line"); done < <(detect_targets)
  fi
  if [ ${#TARGETS[@]} -eq 0 ]; then echo "没有可卸载的目标（安装记录为空，也未探测到技能目录）"; exit 0; fi
  removed=()
  for t in "${TARGETS[@]}"; do
    [ -d "$t" ] || { removed+=("$t"); continue; }
    find "$t" -maxdepth 1 -type l 2>/dev/null | while read -r l; do
      dest="$(readlink "$l")"
      case "$dest" in
        "$ROOT"/*) echo "移除 $l"; [ "$DRY" = 0 ] && rm -f "$l";;
      esac
    done
    removed+=("$t")
  done
  [ "$DRY" = 0 ] && record_forget "${removed[@]}"
  echo "卸载完成"
  exit 0
fi

# ---------- 选场景包 ----------
if [ -z "$PROFILES" ]; then
  echo "可用场景包:"
  for f in "$ROOT"/bundles/*.yaml; do
    n="$(basename "$f" .yaml)"
    dn="$(awk -F'"' '/^display_name:/{print $2}' "$f")"
    ds="$(awk -F'"' '/^description:/{print $2}' "$f")"
    echo "  - $n  $dn — $ds"
  done
  printf '选择（逗号分隔，回车=coding）: '
  read -r pick
  PROFILES="${pick:-coding}"
fi
if [ "$PROFILES" = "all" ]; then
  PICK=(); while IFS= read -r f; do PICK+=("$(basename "$f" .yaml)"); done < <(ls "$ROOT"/bundles/*.yaml)
else
  IFS=',' read -ra PICK <<< "$PROFILES"
fi

SKILLS=()
INTEGS=()
for p in "${PICK[@]}"; do
  bf="$ROOT/bundles/$p.yaml"
  if [ ! -f "$bf" ]; then echo "⚠ 场景包不存在，跳过: $p" >&2; continue; fi
  while read -r s; do SKILLS+=("$s"); done < <(parse_list "$bf" skills)
  while read -r s; do INTEGS+=("$s"); done < <(parse_list "$bf" integrations)
done
SKILLS=(onboarding $(printf '%s\n' ${SKILLS[@]+"${SKILLS[@]}"} | awk 'NF && !seen[$0]++'))

# ---------- 目标目录 ----------
if [ ${#TARGETS[@]} -eq 0 ]; then
  while IFS= read -r line; do [ -n "$line" ] && TARGETS+=("$line"); done < <(detect_targets)
fi
if [ ${#TARGETS[@]} -eq 0 ]; then
  echo "未探测到任何 AI 员工技能目录。用 --target <目录> 指定，或加 --create 自动创建 ~/.agents/skills。"
  exit 1
fi

echo "== 安装场景包: ${PICK[*]} =="
[ "${#INTEGS[@]}" -gt 0 ] && echo "相关工具接入（按需运行 onboarding 引导配置）: $(printf '%s ' "${INTEGS[@]}")"

missing=()
installed_targets=()
for t in "${TARGETS[@]}"; do
  if [ ! -d "$t" ]; then
    if [ "$CREATE" = 1 ]; then run "mkdir -p '$t'"; else echo "⚠ 目标不存在，跳过（加 --create 可创建）: $t"; continue; fi
  fi
  installed_targets+=("$t")
  echo "-- $t"
  for s in "${SKILLS[@]}"; do
    src="$(resolve_skill_dir "$s" 2>/dev/null || true)"
    if [ -z "$src" ]; then missing+=("$s"); continue; fi
    link="$t/$s"
    if [ -e "$link" ] || [ -L "$link" ]; then
      cur="$(readlink "$link" 2>/dev/null || echo nonlink)"
      case "$cur" in "$ROOT"/*) echo "  = $s 已链接";; *) echo "  ⚠ 冲突，跳过: ${link}（已存在且不指向本仓库）";; esac
      continue
    fi
    run "ln -s '$src' '$link'" && echo "  + $s"
  done
  if [ -d "$ROOT/playbooks" ]; then
    plink="$t/ai-os-playbooks"
    if [ -e "$plink" ] || [ -L "$plink" ]; then
      pcur="$(readlink "$plink" 2>/dev/null || echo nonlink)"
      case "$pcur" in "$ROOT"/playbooks) echo "  = playbooks 已链接";; *) echo "  ⚠ 冲突，跳过 playbooks: ${plink}";; esac
    else
      run "ln -s '$ROOT/playbooks' '$plink'" && echo "  + playbooks"
    fi
  fi
done

if [ ${#missing[@]} -gt 0 ]; then
  echo
  echo "以下技能尚未在仓库中（可能需先运行 ./third_party/fetch-pstack.sh）:"
  printf '  - %s\n' "$(printf '%s\n' "${missing[@]}" | awk '!seen[$0]++')"
fi

if [ "$DRY" = 0 ] && [ ${#installed_targets[@]} -gt 0 ]; then
  pstr=$(IFS=,; echo "${PICK[*]}")
  record_install "$pstr" "${installed_targets[@]}"
  echo
  echo "安装记录: ${REC#"$ROOT"/}（${#installed_targets[@]} 个目标）"
fi
echo
echo "完成。下一步：对 AI 员工说「读取 onboarding 技能完成初始化」；体检运行 ./scripts/doctor.sh"
