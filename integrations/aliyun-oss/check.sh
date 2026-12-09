#!/usr/bin/env bash
# 阿里云 OSS 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.aliyun-oss-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }
for _d in "$HOME"/Library/Python/*/bin "$HOME/.local/bin"; do
  [ -d "$_d" ] && case ":$PATH:" in *":$_d:"*) ;; *) PATH="$_d:$PATH";; esac
done

if ! command -v aliyun >/dev/null 2>&1; then
  echo "ALIYUN-OSS 未安装 aliyun-cli"; exit 3
fi

ak="$(cred ALIBABA_CLOUD_ACCESS_KEY_ID access-key-id)"
sk="$(cred ALIBABA_CLOUD_ACCESS_KEY_SECRET access-key-secret)"
if [ -n "$ak" ] && [ -z "${ALIBABA_CLOUD_ACCESS_KEY_ID:-}" ]; then export ALIBABA_CLOUD_ACCESS_KEY_ID="$ak"; fi
if [ -n "$sk" ] && [ -z "${ALIBABA_CLOUD_ACCESS_KEY_SECRET:-}" ]; then export ALIBABA_CLOUD_ACCESS_KEY_SECRET="$sk"; fi

out=$(aliyun oss ls 2>&1)
code=$?
if [ "$code" -eq 0 ]; then
  echo "ALIYUN-OSS 就绪（只读列出存储桶）"; exit 0
fi
if echo "$out" | grep -qiE 'InvalidAccessKeyId|SignatureDoesNotMatch|not configured|credentials|AccessKey|Unauthorized|Missing'; then
  echo "ALIYUN-OSS 未配置或凭证失效（aliyun configure，或钥匙串 ai-os.aliyun-oss-*）"; exit 2
fi
echo "ALIYUN-OSS 检测失败：$(printf '%s' "$out" | head -c 200)"; exit 4
