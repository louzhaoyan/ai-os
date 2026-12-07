#!/usr/bin/env bash
# GitLab 只读自检：0=就绪 2=缺凭证 3=缺CLI/网络失败
set -u
base="${GITLAB_BASE_URL:-$(security find-generic-password -a "$USER" -s ai-os.gitlab-url -w 2>/dev/null)}"
token="${GITLAB_TOKEN:-$(security find-generic-password -a "$USER" -s ai-os.gitlab-token -w 2>/dev/null)}"
host="${base:-https://gitlab.com}"
if [ -z "$token" ]; then
  echo "GITLAB 未配置令牌（见 integrations/gitlab/SETUP.md）"; exit 2
fi
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 \
  -H "PRIVATE-TOKEN: $token" "$host/api/v4/user" || echo 000)
if [ "$code" = "200" ]; then
  echo "GITLAB 就绪 ($host)"; exit 0
elif [ "$code" = "401" ]; then
  echo "GITLAB 令牌无效或过期（HTTP 401），请重新申请"; exit 2
else
  echo "GITLAB 检测失败（HTTP ${code}, ${host}，网络或权限问题）"; exit 4
fi
