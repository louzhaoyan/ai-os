#!/usr/bin/env bash
# Jira 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.jira-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

url="$(cred JIRA_URL url)"; email="$(cred JIRA_EMAIL email)"; token="$(cred JIRA_API_TOKEN api-token)"
[ -n "$url" ] && [ -n "$email" ] && [ -n "$token" ] || { echo "JIRA 未配置（钥匙串 ai-os.jira-url/email/api-token）"; exit 2; }
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -u "$email:$token" "$url/rest/api/3/myself" 2>/dev/null || echo 000)
[ "$code" = 200 ] && { echo "JIRA 就绪（$url）"; exit 0; }
[ "$code" = 401 ] && { echo "JIRA 凭证无效（401）"; exit 2; }
echo "JIRA 检测失败（HTTP $code，网络或权限问题）"; exit 4
