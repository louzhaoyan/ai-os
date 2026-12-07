#!/usr/bin/env bash
# TAPD 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.tapd-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

u="$(cred TAPD_API_USER api-user)"; t="$(cred TAPD_API_TOKEN api-token)"; ws="$(cred TAPD_WORKSPACE_ID workspace-id)"
[ -n "$u" ] && [ -n "$t" ] || { echo "TAPD 未配置（钥匙串 ai-os.tapd-api-user / ai-os.tapd-api-token）"; exit 2; }
if [ -n "$ws" ]; then
  code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 -u "$u:$t" "https://api.tapd.cn/workspaces/projects?workspace_id=$ws" 2>/dev/null || echo 000)
  [ "$code" = 200 ] && { echo "TAPD 就绪（workspace $ws）"; exit 0; }
  [ "$code" = 401 ] && { echo "TAPD 凭证无效（401）"; exit 2; }
  echo "TAPD 检测失败（HTTP $code，网络或权限问题）"; exit 4
fi
echo "TAPD 凭证已配置；补 ai-os.tapd-workspace-id 后可做连通验证"; exit 0
