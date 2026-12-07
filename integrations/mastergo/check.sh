#!/usr/bin/env bash
# MasterGo 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.mastergo-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

mcp="$(cred MASTERGO_MCP_URL mcp-url)"
if [ -n "$mcp" ]; then echo "MASTERGO 以 MCP 接入：$mcp（在 AI 平台侧验证连接）"; exit 0; fi
token="$(cred MASTERGO_TOKEN token)"
if [ -z "$token" ]; then echo "MASTERGO 未配置（推荐团队 MCP；或钥匙串 ai-os.mastergo-token）"; exit 2; fi
echo "MASTERGO 令牌已配置；探测端点以 MasterGo 开放平台文档为准，建议在 MCP 中实测"; exit 0
