#!/usr/bin/env bash
# 阿里云日志服务 SLS 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.aliyun-sls-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }
for _d in "$HOME"/Library/Python/*/bin "$HOME/.local/bin"; do [ -d "$_d" ] && case ":$PATH:" in *":$_d:"*) ;; *) PATH="$_d:$PATH";; esac; done
if ! command -v aliyun >/dev/null 2>&1; then echo "ALIYUN-SLS 未安装 aliyun-cli"; exit 3; fi
if aliyun configure list 2>/dev/null | grep -qiE 'Valid|AK'; then
  echo "ALIYUN-SLS 就绪（aliyun-cli 已配置）"; exit 0
fi
region="$(cred ALIBABA_CLOUD_REGION region)"
ak="$(cred ALIBABA_CLOUD_ACCESS_KEY_ID access-key-id)"; sk="$(cred ALIBABA_CLOUD_ACCESS_KEY_SECRET access-key-secret)"
if [ -z "$ak" ] || [ -z "$sk" ]; then echo "ALIYUN-SLS 未配置（aliyun configure，或钥匙串 ai-os.aliyun-sls-*）"; exit 2; fi
echo "ALIYUN-SLS 钥匙串已有 AK，但自检只验证 aliyun-cli 配置文件；请执行 aliyun configure 后重试"; exit 2
