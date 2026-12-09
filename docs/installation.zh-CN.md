# 安装指南（从零到可用）

[English](./installation.en.md)

本仓库是一套引擎中立的 AI 员工能力包。安装的本质是：把仓库里的技能目录**软链**到各 AI 员工读取的技能目录，并按你的工作场景配置所需工具的接入。

## 1. 前置条件

- macOS（脚本在系统自带 bash 3.2 上验证；Linux 同理可用；Windows 建议在 WSL2 中操作）；
- `git`、`python3`（安装记录用）、`curl`；
- 至少安装一个 AI 员工，并知道它的技能目录。安装器会自动探测：

| AI 员工 | 技能目录 |
|---|---|
| 通用 / 飞书 Tag | `~/.agents/skills` |
| Codex | `~/.codex/skills` |
| Claude Code | `~/.claude/skills` |
| Gemini CLI | `~/.gemini/skills` |
| Trae | `~/.trae/skills` |

目录不存在时加 `--create` 自动创建，或用 `--target <目录>` 手动指定。

## 2. 安装步骤

```bash
# ① 克隆仓库
git clone <your-repo-url> ai-os
cd ai-os

# ② 拉取第三方技能（MIT 协议的 pstack；coding、bug 场景包引用了它们，建议执行）
./third_party/fetch-pstack.sh

# ③ 环境体检：看探测到哪些 AI 员工目录、基础工具和工具接入是否就绪
./scripts/doctor.sh

# ④ 安装（默认软链，不复制文件）
./install.sh                # 交互式：勾选场景包，自动安装到探测到的全部目录
```

非交互与常用参数：

```bash
./install.sh --profile coding,bug        # 指定场景包
./install.sh --all                       # 七个场景包全装
./install.sh --target ~/.codex/skills    # 只装到指定目录（可多次传 --target）
./install.sh --create                    # 目标目录不存在时自动创建
./install.sh --dry-run                   # 只打印将执行的动作，不改任何东西
```

场景包：`coding`（编程）、`bug`（缺陷维护）、`api`（接口）、`database`（数据库）、`design`（设计图）、`prototype`（原型）、`storage`（对象存储）。

## 3. 首次初始化

安装完成后，对你的 AI 员工说：

> 读取 onboarding 技能完成初始化。

它会：运行体检 → 按你**已安装的场景包**列出需要的工具接入 → 逐项引导你配置 → 用自检脚本验证。你没装的场景不会向你索要任何密钥。

## 4. 配置工具接入（按需）

每个集成在 `integrations/<名称>/` 下有三件套：

- `SETUP.md`：申请入口、最小权限、落盘命令；
- `manifest.yaml`：凭证清单（环境变量与 macOS 钥匙串服务名一一对应）；
- `check.sh`：只读自检。

凭证三种落盘方式，按推荐顺序：CLI 登录 → macOS 钥匙串 → 环境变量。三处（文档、清单、自检）使用**同一个钥匙串服务名**，按 SETUP 的命令配置后自检一定能读到。例如：

```bash
security add-generic-password -a "$USER" -s ai-os.github-token -w
./integrations/github/check.sh
```

自检退出码含义：`0` 就绪；`2` 缺凭证/凭证失效/违反只读约定；`3` 缺 CLI（可忽略）；`4` 网络或权限失败（**不要**当成"没配置"忽略）。

墨刀、Axure 等没有个人 API 的工具走分享链接 + 浏览器，不需要任何凭证。

## 5. 更新与卸载

```bash
git pull                    # 软链即时生效；第三方技能有更新时重跑 fetch 脚本
./third_party/fetch-pstack.sh

./install.sh --uninstall    # 按安装记录移除本仓库创建的软链（不删你的其他文件）
```

## 6. 常见问题

- **安装提示某些技能"尚未在仓库中"**：先执行第 ② 步拉取第三方技能，再重装。
- **体检显示 4（检测失败）**：多为网络不通、来源 IP 未加白或账号权限不足，按提示处理；它与"没配凭证"是两回事。
- **想给另一个 AI 员工也装上**：确认它的技能目录存在，再执行一次 `./install.sh --target <目录>`。
- **ACP 多引擎（Claude Code / Codex / Trae / Kiro / 豆包 CLI）**：见 [acp-multi-agent-setup.zh-CN.md](./acp-multi-agent-setup.zh-CN.md)。
