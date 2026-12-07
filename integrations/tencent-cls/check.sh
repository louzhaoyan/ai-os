#!/usr/bin/env bash
# 腾讯云 CLS 只读自检：0=就绪 2=缺凭证/凭证失效 3=缺CLI 4=网络或权限失败
set -u
# 兼容非登录 shell：补 Python 用户 bin 与 ~/.local/bin
for _d in "$HOME"/Library/Python/*/bin "$HOME/.local/bin"; do
  [ -d "$_d" ] && case ":$PATH:" in *":$_d:"*) ;; *) PATH="$_d:$PATH";; esac
done
region="${1:-${TENCENTCLOUD_REGION:-ap-beijing}}"
if ! command -v tccli >/dev/null 2>&1; then
  echo "TENCENT-CLS 未安装 tccli（pip install tccli 后 tccli configure）"; exit 3
fi
out=$(tccli cls DescribeTopics --region "$region" --Limit 1 2>&1)
if echo "$out" | grep -q '"RequestId"'; then
  echo "TENCENT-CLS 就绪（region=${region}）"; exit 0
elif echo "$out" | grep -qiE 'AuthFailure|SecretId|signature'; then
  echo "TENCENT-CLS 密钥无效或过期，请重新 tccli configure"; exit 2
else
  echo "TENCENT-CLS 检测失败：$(echo "$out" | head -c 200)"; exit 4
fi
