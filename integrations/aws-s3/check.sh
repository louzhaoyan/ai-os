#!/usr/bin/env bash
# 亚马逊云 S3 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.aws-s3-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

if ! command -v aws >/dev/null 2>&1; then
  echo "AWS-S3 未安装 aws-cli"; exit 3
fi

ak="$(cred AWS_ACCESS_KEY_ID access-key-id)"
sk="$(cred AWS_SECRET_ACCESS_KEY secret-access-key)"
region="$(cred AWS_DEFAULT_REGION region)"
if [ -n "$ak" ] && [ -z "${AWS_ACCESS_KEY_ID:-}" ]; then export AWS_ACCESS_KEY_ID="$ak"; fi
if [ -n "$sk" ] && [ -z "${AWS_SECRET_ACCESS_KEY:-}" ]; then export AWS_SECRET_ACCESS_KEY="$sk"; fi
if [ -n "$region" ] && [ -z "${AWS_DEFAULT_REGION:-}" ]; then export AWS_DEFAULT_REGION="$region"; fi

out=$(aws s3api list-buckets --query 'Buckets[].Name' --output text 2>&1)
code=$?
if [ "$code" -eq 0 ]; then
  echo "AWS-S3 就绪（只读列出存储桶）"; exit 0
fi
if echo "$out" | grep -qiE 'Unable to locate credentials|could not be found|ExpiredToken|InvalidClientTokenId|SignatureDoesNotMatch|InvalidAccessKeyId|AuthFailure'; then
  echo "AWS-S3 未配置或凭证失效（aws configure，或钥匙串 ai-os.aws-s3-*）"; exit 2
fi
echo "AWS-S3 检测失败：$(printf '%s' "$out" | head -c 200)"; exit 4
