#!/usr/bin/env bash
# Axure Cloud（原型） 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.axure-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

echo "Axure Cloud（原型）：通过分享链接/浏览器接入，无需本地密钥，天然可用"
exit 0
