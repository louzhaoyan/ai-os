#!/usr/bin/env bash
# Gitee（码云） 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.gitee-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

token="$(cred GITEE_TOKEN token)"
[ -n "$token" ] || { echo "GITEE 未配置（钥匙串 ai-os.gitee-token 或 GITEE_TOKEN）"; exit 2; }
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 "https://gitee.com/api/v5/user?access_token=$token" 2>/dev/null || echo 000)
[ "$code" = 200 ] && { echo "GITEE 就绪"; exit 0; }
[ "$code" = 401 ] && { echo "GITEE 令牌无效（401）"; exit 2; }
echo "GITEE 检测失败（HTTP $code，网络或权限问题）"; exit 4
