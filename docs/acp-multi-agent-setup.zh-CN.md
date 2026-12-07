# 搭建 ACP 多 AI 引擎环境

> 一份面向使用者的搭建说明：装好飞书本机连接器 axontag 后，把 Claude Code、Codex、Trae、Kiro（CodeM）、豆包 CLI 等多个编码引擎接进来，让飞书 AI 员工可以按任务调度不同引擎。

[English version](./acp-multi-agent-setup.en.md) · 连接器安装与日常排障见 [../integrations/acp-axontag/SETUP.md](../integrations/acp-axontag/SETUP.md)

---

## 架构：一个连接器，多个引擎

```
飞书里的云端 AI 员工（协调者）
        │  ACP（Agent Client Protocol）长连接
        ▼
本机连接器 axontag（launchd 常驻，统一调度入口）
        │
        ├── Claude Code（自带适配器，引擎需自行安装登录）
        ├── Codex（npm 全局安装）
        ├── Trae CLI
        ├── Kiro / CodeM 座位
        └── 豆包 CLI（安装后由连接器自动识别桥接）
```

连接器只负责通道和调度；**每个引擎是独立软件、用你自己的账号登录**，引擎掉登录要回各自的客户端处理，重启连接器不能解决。

> 本指南基于 macOS 实测；Windows / Linux 以各官方安装脚本与 axontag 官方说明为准。

---

## 第 0 步：前置条件

- 已安装并登录 axontag（未装先看 [连接器安装指南](../integrations/acp-axontag/SETUP.md)）；
- Node.js 较新版本（Claude Code 适配器依赖 Node/npm，检测命令会提示具体要求）；
- 各引擎需要各自的账号与可用额度。

## 第 1 步：装连接器并确认在线

```bash
curl -fsSL https://ai.feishu.cn/client/install/axontag.sh | bash
axontag auth login        # 浏览器授权
axontag install           # 装为系统服务（开机自启、异常自动重启）
axontag start
axontag status            # 看到「运行中」「长连接: 在线」即可
```

## 第 2 步：安装编码引擎（按需，不必全装）

| 引擎 | 安装 | 安装后必做 |
|---|---|---|
| **Claude Code** | `curl -fsSL https://claude.ai/install.sh \| bash`（默认装到 `~/.local/bin/claude`） | 终端跑一次 `claude` 完成登录 |
| **Codex** | `npm install -g @openai/codex@latest` | 跑一次 `codex` 完成登录/初始化 |
| **Trae CLI** | 按 Trae 官方方式安装 CLI | 跑一次 Trae CLI 确认登录未过期 |
| **Kiro / CodeM** | 按 Kiro（或 CodeM 座位）官方方式安装 CLI | 确认其默认模型座位可用 |
| **豆包 CLI** | 按豆包官方方式安装 | 安装后 `axontag restart`，连接器会自动识别桥接，无需手工改配置 |

提示：

- Claude Code 装到非默认路径时，在 shell profile 里 `export CLAUDE_CODE_EXECUTABLE=/实际路径/claude`；
- 一台机器可以同时装多个引擎，彼此不冲突；按任务选用，不是装了就必须全用。

## 第 3 步：用官方检测命令逐项验收

```bash
axontag local-agent detect
```

输出会分别报告：Node.js 版本、Claude 适配器版本、Claude Code 是否就绪、Codex / Trae CLI / Kiro 的模型探测结果。期望看到各引擎「可用 / 有可选模型」；末尾提示「需要修复」时，按它给出的命令处理后重新检测。

检测通过的典型片段：

```text
  Node.js: v24
  claude 适配器: 0.100.0
  traecli 模型: 1 个可选，当前 default
  kiro 模型: 1 个可选，当前 default
```

## 第 4 步：在飞书里调用

1. 在飞书 AI 员工的「添加本地智能体 / 本地 Agent」入口选择已检测到的引擎；
2. 新建一个会话，先派**最小验证任务**，例如让它执行 `date && echo OK`；
3. 能返回本机执行结果，说明「云端 AI → 连接器 → 引擎」整条链路已通，再派真实开发任务。

多引擎协作的任务分派规则（单一写者、自包含任务书、小步提交、并行边界、交接单、强制验收）见 [../playbooks/multi-agent-orchestration.md](../playbooks/multi-agent-orchestration.md)。

---

## 常见问题（以 detect 输出为准）

| detect 现象 | 原因 | 处理 |
|---|---|---|
| `Claude Code: 未安装` | 引擎本体没装 | `curl -fsSL https://claude.ai/install.sh \| bash`，再跑 `claude` 登录 |
| Codex 报 `Missing optional dependency @openai/codex-darwin-arm64` | 全局 Codex 安装不完整/架构包缺失 | `npm install -g @openai/codex@latest` 重装后重新 detect |
| traecli / kiro 模型探测失败 | 引擎未登录或座位失效 | 运行对应 CLI 重新登录/检查座位 |
| 适配器版本相关报错 | axontag 版本旧 | `axontag update` 后重新 detect |
| 引擎能选中但任务报 401/403 | 该引擎登录态过期 | 回对应引擎客户端重新登录（不用动连接器） |
| 任务跑一会儿报"客户端重启" | 连接器自动更新/异常后被系统拉起 | 等约 30 秒重派；反复出现再 `axontag restart` |

## 维护命令

```bash
axontag status            # 服务与长连接状态
axontag local-agent detect # 引擎环境体检
axontag logs              # 长连接日志
axontag update            # 更新连接器（会短暂中断任务）
axontag prevent-sleep on  # 长任务期间防止系统休眠
```

## 安全提醒

- 各引擎使用你本人的账号与权限，遵守对应平台的使用条款；
- 不要在引擎的任务书、提交信息或日志里粘贴密钥；
- 连接器在本机以登录用户权限常驻，离开电脑时锁屏。
