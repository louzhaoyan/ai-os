#!/usr/bin/env bash
# 腾讯云 COS 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效  3=缺 CLI  4=网络或权限等检测失败
set -u
for _d in "$HOME/.local/bin" "$HOME/bin"; do
  [ -d "$_d" ] && case ":$PATH:" in *":$_d:"*) ;; *) PATH="$_d:$PATH";; esac
done

if ! command -v coscli >/dev/null 2>&1; then
  echo "TENCENT-COS 未安装 coscli"; exit 3
fi
if [ ! -f "$HOME/.cos.yaml" ]; then
  echo "TENCENT-COS 未配置（本机执行 coscli config init）"; exit 2
fi

out=$(coscli ls </dev/null 2>&1)
code=$?
if [ "$code" -eq 0 ] && echo "$out" | grep -qiE 'BUCKET NAME|TOTAL BUCKETS'; then
  echo "TENCENT-COS 就绪（只读列出存储桶）"; exit 0
fi
if [ "$code" -eq 0 ]; then
  echo "TENCENT-COS 就绪（coscli ls 已返回）"; exit 0
fi
if echo "$out" | grep -qiE 'SecretId|SecretKey|AuthFailure|signature|credential|未配置|config init'; then
  echo "TENCENT-COS 密钥无效、过期或未配置，请重新 coscli config init"; exit 2
fi
echo "TENCENT-COS 检测失败：$(printf '%s' "$out" | head -c 200)"; exit 4
