# 接入 Figma

## 用途

读取设计稿节点、样式与标注，支撑走查与还原核对

## 申请入口

Figma → Settings → Security → Personal access tokens

## 最小权限

File content: Read only

## AI 对用户的标准话术

> 要使用「Figma」能力，需要一次接入：Figma → Settings → Security → Personal access tokens；权限只要File content: Read only就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：无强制 CLI，REST API；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.figma-token -w   # FIGMA_TOKEN：Personal Access Token
security add-generic-password -a "$USER" -s ai-os.figma-file-key -w   # FIGMA_FILE_KEY：常用文件 Key
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export FIGMA_TOKEN=...   # Personal Access Token
export FIGMA_FILE_KEY=...   # 常用文件 Key
```

## 验证

```bash
./integrations/figma/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
