#!/usr/bin/env bash
# Figma 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.figma-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

fk="$(cred FIGMA_FILE_KEY file-key)"
token="$(cred FIGMA_TOKEN token)"
[ -n "$token" ] || { echo "FIGMA 未配置（钥匙串 ai-os.figma-token）"; exit 2; }
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -H "X-Figma-Token: $token" https://api.figma.com/v1/me 2>/dev/null || echo 000)
[ "$code" = 200 ] && { echo "FIGMA 就绪"; exit 0; }
[ "$code" = 401 ] && { echo "FIGMA 令牌无效（401）"; exit 2; }
echo "FIGMA 检测失败（HTTP $code，网络或权限问题）"; exit 4
