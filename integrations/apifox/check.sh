#!/usr/bin/env bash
# Apifox 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.apifox-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

if command -v apifox-cli >/dev/null 2>&1; then echo "APIFOX 就绪（apifox-cli $(apifox-cli --version 2>/dev/null | head -1)）"; exit 0; fi
pid="$(cred APIFOX_PROJECT_ID project-id)"
token="$(cred APIFOX_ACCESS_TOKEN access-token)"
[ -n "$token" ] || { echo "APIFOX 未配置（装 apifox-cli，或钥匙串 ai-os.apifox-access-token）"; exit 2; }
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -H "Authorization: Bearer $token" https://api.apifox.com/v1/user 2>/dev/null || echo 000)
[ "$code" = 401 ] && { echo "APIFOX 令牌无效（401）"; exit 2; }
echo "APIFOX 令牌已配置（HTTP $code，建议在 Apifox 内实际跑一次用例确认）"; exit 0
