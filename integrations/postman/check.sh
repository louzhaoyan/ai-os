#!/usr/bin/env bash
# Postman 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.postman-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

command -v newman >/dev/null 2>&1 && echo "提示：已装 newman，可跑集合回归"
key="$(cred POSTMAN_API_KEY api-key)"
[ -n "$key" ] || { echo "POSTMAN 未配置（钥匙串 ai-os.postman-api-key；newman 跑本地集合不需要 Key）"; exit 2; }
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -H "X-Api-Key: $key" https://api.getpostman.com/me 2>/dev/null || echo 000)
[ "$code" = 200 ] && { echo "POSTMAN 就绪（api.getpostman.com/me）"; exit 0; }
[ "$code" = 401 ] && { echo "POSTMAN Key 无效（401）"; exit 2; }
echo "POSTMAN 检测失败（HTTP $code，网络或权限问题）"; exit 4
