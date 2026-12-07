#!/usr/bin/env bash
# Sentry 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.sentry-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

token="$(cred SENTRY_AUTH_TOKEN auth-token)"; org="$(cred SENTRY_ORG org)"; url="$(cred SENTRY_URL url)"; url="${url:-https://sentry.io}"
[ -n "$token" ] && [ -n "$org" ] || { echo "SENTRY 未配置（钥匙串 ai-os.sentry-auth-token / ai-os.sentry-org）"; exit 2; }
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -H "Authorization: Bearer $token" "$url/api/0/organizations/$org/" 2>/dev/null || echo 000)
[ "$code" = 200 ] && { echo "SENTRY 就绪（$org）"; exit 0; }
[ "$code" = 401 ] && { echo "SENTRY 令牌无效（401）"; exit 2; }
echo "SENTRY 检测失败（HTTP $code，网络或权限问题）"; exit 4
