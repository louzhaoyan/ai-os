#!/usr/bin/env bash
# GitHub 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.github-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  echo "GITHUB 就绪（gh 已登录）"; exit 0
fi
token="$(cred GITHUB_TOKEN token)"
if [ -z "$token" ]; then echo "GITHUB 未配置（gh auth login 或钥匙串 ai-os.github-token）"; exit 2; fi
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -H "Authorization: Bearer $token" https://api.github.com/user 2>/dev/null || echo 000)
[ "$code" = 200 ] && { echo "GITHUB 就绪（token）"; exit 0; }
[ "$code" = 401 ] && { echo "GITHUB 令牌无效（401），请重新申请"; exit 2; }
echo "GITHUB 检测失败（HTTP $code，网络或权限问题）"; exit 4
