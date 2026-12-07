#!/usr/bin/env bash
# axontag（飞书 ACP 连接器）只读自检
# 0=连接器运行中且长连接在线  2=已安装但服务未运行/需登录  3=未安装
set -u
command -v axontag >/dev/null 2>&1 || { [ -x "$HOME/.local/bin/axontag" ] && PATH="$HOME/.local/bin:$PATH"; }
if ! command -v axontag >/dev/null 2>&1; then
  echo "ACP 未安装 axontag（见 integrations/acp-axontag/SETUP.md）"; exit 3
fi
ver="$(axontag --version 2>/dev/null | head -1)"
st="$(axontag status 2>&1 | tr -d '\033' | sed 's/\[[0-9;]*m//g')"
if echo "$st" | grep -q '运行状态:.*运行中' && echo "$st" | grep -q '长连接:.*在线'; then
  pid="$(echo "$st" | awk -F'PID:' '/PID:/{print $2}' | awk '{print $1; exit}')"
  echo "ACP 就绪（${ver}，运行中，长连接在线，PID ${pid:-?}）"; exit 0
fi
if echo "$st" | grep -q '安装状态:.*已安装'; then
  echo "ACP 已安装但服务未运行（${ver}）：执行 axontag start，首次使用先 axontag auth login"
  exit 2
fi
echo "ACP 状态未知（${ver}）：执行 axontag auth login && axontag install && axontag start"
exit 2
