---
name: acp-multi-ai-setup-for-others
description: 给第一次接触的同事用的从零搭建指南：在自己的 Mac 上装飞书 ACP 本机连接器 axontag，并把 Trae、Codex、Claude Code、CodeM/Kiro、Gemini 等本地编码引擎逐个接进来，最后用 check.sh 与最小任务验收。所有命令均在本机实测（除文中明确标注「未实测」的步骤）。
---

# 从零搭建 ACP 多 AI 环境（给第一次接触的同事）

> 本文所有命令、输出、版本号都在一台 macOS arm64 机器上实测过，实测时间 **2026-12-08 15:09 CST**。
> 文中标 **【未实测】** 的步骤是受环境限制没做过的，以官方文档为准，别当成已验证。
> 只想日常排障、不需要从零搭的，看更短的 [../integrations/acp-axontag/SETUP.md](../integrations/acp-axontag/SETUP.md)；引擎侧细节的旧版说明见 [../docs/acp-multi-agent-setup.zh-CN.md](../docs/acp-multi-agent-setup.zh-CN.md)。

---

## 1. 它是什么

**ACP（Agent Client Protocol）** 是「客户端」和「编码智能体」之间的标准协议：客户端负责收发任务与展示，智能体负责在本机读写文件、跑命令。协议本身不规定谁家模型，所以一个客户端可以同时挂多个引擎。

**axontag** 是飞书这边的 **本机连接器**（命令行名 `axontag`，安装后还会有一个旧名字的软链接 `ai-coworker`）：

- 它在你的 Mac 上以系统服务常驻，用 **ACP 长连接**接住飞书里云端 AI 员工派下来的任务；
- 任务落到本机后，再由它按你选的引擎，通过各引擎自己的 ACP 入口（例如 `traecli acp serve`）把活派下去；
- 引擎是**独立软件、用你自己的账号登录**，axontag 只做通道与调度，不代替引擎登录。

### 三层链路（故障必须先分层，别一上来就重装）

| 层 | 是什么 | 实测怎么查 | 典型症状 |
|---|---|---|---|
| ① 设备连接层 | 电脑联网/不休眠 + `axontag` 进程在跑 | `axontag status`、`launchctl list \| grep -i axon` | 设备离线、任务完全派不出去 |
| ② ACP 会话层 | 连接器与云端的 ACP 长连接 | `axontag status` 的「长连接: 在线」、`axontag logs` | 任务跑到一半失败，报「客户端在任务执行过程中重启」 |
| ③ 引擎层 | 各引擎自己的登录态、座位、模型探测 | `axontag local-agent detect`、`~/.anyclaw/acp-agents/<引擎>/models.json` | 任务能派下去但报 401/403、未登录、模型探测失败 |

---

## 2. 环境要求

| 项 | 要求 | 本机实测值 |
|---|---|---|
| 系统 | macOS（arm64 或 x86_64）。安装脚本也支持 Linux x86_64/arm64，Windows 用 PowerShell 版 | macOS arm64 |
| Node.js | 建议 ≥ 20（连接器自带的 claude 适配器与 CodeM 都需要 Node）。CodeM 启动器原文要求 `Node.js 20.10.0+` | `axontag local-agent detect` 报 `Node.js: v24`（实际解析到 `~/.nvm/versions/node/v24.14.0/bin/node`）；系统默认 `/opt/homebrew/bin/node` 为 v25.7.0 |
| 磁盘/权限 | 装在用户目录，不需要 sudo；会写 `~/Library/Application Support/axontag`、`~/Library/LaunchAgents/io.axontag.*.plist` | 已确认 |
| 账号 | 飞书账号（浏览器授权）；各引擎各自账号与额度 | 已确认 |

```bash
# 实测：确认 Node 与架构
node -v && uname -m
```

---

## 3. 安装连接器（4 条命令）

```bash
# 3.1 安装（以 integrations/acp-axontag/SETUP.md 里的地址为准）
curl -fsSL https://ai.feishu.cn/client/install/axontag.sh | bash

# 3.2 授权（默认打开浏览器；也可直接传 OpenAPI Key）
axontag auth login

# 3.3 装成系统服务（launchd，开机自启、异常退出自动拉起）
axontag install

# 3.4 启动并看状态
axontag start && axontag status
```

实测要点：

- 安装脚本地址实测可达：`curl -sI https://ai.feishu.cn/client/install/axontag.sh` 返回 `HTTP 200`，脚本内容是「ai-coworker 一键安装/更新脚本」（同一脚本有两个域名，`ai.feishu.cn` 与 `tag.feishu.cn` 均可）；Windows 版为 `irm https://tag.feishu.cn/client/install/ai-coworker.ps1 | iex`。
- 脚本支持免交互授权：`... | bash -s <KEY>` 或先 `export ANYGEN_OPENAPI_KEY=<KEY>`。**不建议**这么干，密钥会进 shell 历史，用浏览器授权最干净。
- 旧名迁移：本机 `~/.local/bin/ai-coworker` 是指向 `axontag` 的软链接，说明历史上叫 `ai-coworker`；`axontag install -y` 就是给「本机装有旧名版本、不想交互确认」的场景用的。
- `axontag install` 需要先 `auth login`，否则没有可缓存的凭据。

`axontag status` 实测输出（节选，用于确认长什么样）：

```text
[axontag] 服务状态
  服务名称: io.axontag.cli
  安装状态: 已安装
  开机自启: 已启用
  运行状态: 运行中
  安装路径: /Users/<user>/.local/bin/axontag
  数据目录: /Users/<user>/Library/Application Support/axontag
  PID: 4164
  CLI 版本: 0.2.83
  长连接: 在线
```

`axontag auth status` 实测：`已认证 / 类型: runtime`。

### launchd 自启是怎么落的（实测文件）

```bash
launchctl list | grep -i axon        # 实测两行：io.axontag.updater 与 io.axontag.cli(4164)
sed -n '1,40p' ~/Library/LaunchAgents/io.axontag.cli.plist
```

实测 plist 关键字段：`Label=io.axontag.cli`、`ProgramArguments = ~/.local/bin/axontag run`、`RunAtLoad=true`、`KeepAlive{SuccessfulExit=false}`（异常退出才拉起，正常退出不拉起）、日志写入 `~/Library/Application Support/axontag/logs/service.log`。另有独立的 `io.axontag.updater` 负责自动更新，所以升级不需要人工介入。

### 日常只有这几条命令

| 命令 | 作用 | 实测说明 |
|---|---|---|
| `axontag start` | 启动后台服务（`-f` 前台跑，日志打在终端） | 已装服务时一般无需手动起 |
| `axontag stop` / `restart` | 停 / 重启 | 重启会中断正在跑的任务 |
| `axontag status` | 服务 + 长连接 + 防休眠 + 版本 | 唯一权威状态来源 |
| `axontag logs` | 本次服务启动以来的长连接日志 | 报障先看这里 |
| `axontag update` | 检查并更新，**更新后自动重启服务** | 与自动更新器同源 |
| `axontag prevent-sleep on/off` | 长任务期间阻止空闲休眠（仅 macOS/Windows） | 实测当前为「已关闭」 |

卸载：`axontag uninstall` 会删服务与二进制，**认证信息与日志保留**。

---

## 4. 接引擎（逐个做，不必全装）

先记住验收动作只有一个：

```bash
axontag local-agent detect
```

本机实测输出（**原文**，含失败项）：

```text
[axontag] 本地 Agent 检测
  Node.js: v24
  claude 适配器: 0.100.0
  Claude Code: 未安装（AnyGen 使用你自己安装的 Claude Code，不自带）
  claude 模型: 探测失败（Claude Code is not installed on this machine. ...）
  codex 模型: 62 个可选，当前 gpt-6.1-sol[high]
  traecli 模型: 1 个可选，当前 default
  kiro 模型: 1 个可选，当前 default

[axontag] 需要修复 (1 项)
  1. 本机没有 Claude Code——「添加本地智能体」入口照常显示，但新建会话会失败
```

也就是说：`detect` 当前只逐项报告 **claude / codex / traecli / kiro** 四家；其它适配（gemini、coco、cursor）不在这里出现，要自己读 `~/.anyclaw/acp-agents/<引擎>/models.json`（见 4.6）。

### 4.1 Trae / traecli（本机已通）

```bash
# 安装入口：Trae 官方安装包（IDE 自带启动脚本）；CLI 侧由内部 bridge 落到豆包 CLI
# 首次登录
traecli.orig login status    # 实测: Logged in using Trae
# 验证被 axontag 识别
axontag local-agent detect   # 实测: traecli 模型: 1 个可选，当前 default
```

实测细节（容易搞混，务必分清）：

- `/usr/local/bin/trae` **不是** CLI，是 Trae IDE（VS Code 系）的启动包装脚本；`trae --version` 返回 `1.107.1 / arm64`。
- 真正的 CLI 是 `~/.local/bin/traecli`（`traecli 0.214.1`，`installation: public (doubao-cli bridge)`），用法原文：`traecli acp serve | traecli --version | traecli <其他参数转发给真实 traecli>`。
- 原体是 `~/.local/bin/traecli.orig`，它的 help 里明确有 `login / logout / acp / exec / models / review` 等子命令；`traecli.orig login status` 实测 `Logged in using Trae`。
- 模型探测结果来自适配器写的 `~/.anyclaw/acp-agents/traecli/models.json`（`status: ok`，`current: default`，模型名「豆包默认模型」，说明由豆包 CLI 决定）。

### 4.2 Codex（本机已装，CLI 未登录但适配器可用）

```bash
# 安装
npm install -g @openai/codex@latest     # 实测 npm registry 上 @openai/codex 最新为 0.174.0，与本机一致
# 首次登录
codex login                             # 交互登录；codex login status 查状态
# 验证
axontag local-agent detect              # 实测: codex 模型: 62 个可选，当前 gpt-6.1-sol[high]
```

实测细节：本机 `codex-cli 0.174.0` 装在 nvm v24.14.0 下；`codex login status` 实测返回 **`Not logged in`**，而 `detect` 同时报 62 个可选模型 —— 说明适配器探测不依赖该 CLI 的本地登录态。**派真实任务前仍建议先 `codex` 交互一次完成登录**，避免任务跑起来才 401。适配目录 `~/.anyclaw/acp-agents/codex/`（含 `node_modules`、`models.json`，`status: ok`）。

### 4.3 Claude Code（本机**未安装**，这条只写了官方入口，未跑过）

```bash
# 安装（detect 给出的官方入口，默认装到 ~/.local/bin/claude）
curl -fsSL https://claude.ai/install.sh | bash
# 首次登录
claude
# 非默认路径时（装到别处必须设）
export CLAUDE_CODE_EXECUTABLE=/实际路径/claude
# 验证
axontag local-agent detect   # 期望从「Claude Code: 未安装」变为「claude 模型: N 个可选」
```

**【未实测】** 安装与登录两步没在本机执行（会在用户机器上新增软件，按要求不擅自装）。后果：`detect` 明确报「需要修复 1 项：本机没有 Claude Code——添加本地智能体入口照常显示，但新建会话会失败」。适配器本体已装好：`claude 适配器: 0.100.0`，目录 `~/.anyclaw/acp-agents/claude/`（`models.json` 的 `status: error`，错误原文即「Claude Code is not installed on this machine」）。npm 上另有 `@anthropic-ai/claude-code`（实测最新 2.1.337）可作备用安装方式，但 detect 认的是官方脚本装出的 `claude` 可执行文件。

### 4.4 Kiro / CodeM（本机已通，走 CodeM 座位）

```bash
# 安装入口：内部 CodeM 安装包，装完后 ~/.codem/bin/codem 是自动生成的启动器
~/.local/bin/kiro-cli --version     # 实测: kiro-cli (codem bridge) -> 0.1.285 (CodeM)
axontag local-agent detect          # 实测: kiro 模型: 1 个可选，当前 default
```

实测细节：

- `kiro` 没有独立二进制（`command -v kiro` 为空），PATH 里是 `~/.local/bin/kiro-cli`，它就是 CodeM 的桥；`kiro` 的模型名实测为「CodeM 默认模型 —— 不额外指定，走 codem-router/auto」，即座位由 CodeM 提供。
- CodeM 启动器 `~/.codem/bin/codem` 原文要求 `Node.js 20.10.0+`，从 `~/.codem/runtime/current.json` 解析当前 runtime；`codem --version` 实测 `0.1.285 (CodeM)`。
- CodeM 有自己的常驻 daemon：`~/Library/LaunchAgents/com.byted-meego.codem.daemon.plist`（实测存在，含 `CODEM_SKIP_UPDATE_CHECK=1`）。
- ⚠️ 实测副作用：跑 `codem models` 会触发它「检测到 CodeM daemon service 启动定义已漂移，正在自动修复…」。它不是只读命令，排查时别随手跑。

### 4.5 Gemini（codem bridge，桥在、探测挂）

```bash
gemini --version     # 实测: gemini (codem bridge) -> 0.1.285 (CodeM)
cat ~/.anyclaw/acp-agents/gemini/models.json
```

实测 `gemini` 不是独立引擎，就是指向 CodeM 的 bridge；`models.json` 的 `status: error`，错误原文 `initialize failed: Internal error: "server shut down unexpectedly"`。`detect` 不列 gemini，所以**别用它判断 gemini 可用**。修的方向是先把 CodeM daemon 起来（`launchctl list | grep codem`），再让它重新探测；本条未做修复动作，属如实记录的现状。

### 4.6 其它适配（coco / cursor，均不可用）

```bash
ls ~/.anyclaw/acp-agents/          # 实测目录: claude coco codex cursor gemini kiro traecli
```

- `coco`：`~/.local/bin/coco` 实测其实是 `traecli 0.214.1` 的 bridge；`models.json` 报 `Enterprise subscription expired. Please contact your administrator.` → 企业座位过期，不是安装问题。
- `cursor`：`cursor-agent` 实测 `2026.12.01-2cce722`；`models.json` 报 `initialize failed: Internal error: {"details":"Cannot read properties of undefined (reading '_zod')"}` → 适配器与 CLI 版本不匹配，属工具链问题。
- 这两条都**未做修复**，只记录现状。

### 4.7 引擎速查表（本机实测汇总）

| 引擎 | 本机二进制 | 版本（实测） | detect 报告 | 登录态（实测） |
|---|---|---|---|---|
| traecli | `~/.local/bin/traecli`（bridge）/ `traecli.orig` | 0.214.1 | 1 个可选，default | `Logged in using Trae` |
| codex | `~/.nvm/.../v24.14.0/bin/codex` | 0.174.0 | 62 个可选，gpt-6.1-sol[high] | `Not logged in`（适配器仍可用） |
| claude | 无 | — | 未安装（需修复 1 项） | — |
| kiro（CodeM 座位） | `~/.local/bin/kiro-cli` + `~/.codem/bin/codem` | 0.1.285 | 1 个可选，default | 座位可用 |
| gemini | `~/.local/bin/gemini`（codem bridge） | 0.1.285 | 不列 | models.json 报 server shut down |
| coco | `~/.local/bin/coco`（实为 traecli bridge） | 0.214.1 | 不列 | 企业订阅过期 |
| cursor | `~/.local/bin/cursor-agent` | 2026.12.01 | 不列 | 适配器 _zod 报错 |

---

## 5. 验收（两步，缺一不可）

```bash
# 5.1 只读自检脚本（仓库自带）
bash integrations/acp-axontag/check.sh
# 实测输出: ACP 就绪（axontag 0.2.83，运行中，长连接在线，PID 4164）   退出码 0
# 约定: 0=就绪  2=已安装但未运行/需登录  3=未安装

# 5.2 最小任务（证明链路能真跑命令，别拿重要任务试通道）
date && echo OK && trae --version | head -1
# 实测输出: Tue Dec  8 15:09:58 CST 2026 / OK / 1.107.1
```

`check.sh` 的判定口径（实测代码）：`axontag status` 里同时出现「运行状态: 运行中」和「长连接: 在线」才算 0 分；已安装但没跑给 2；没装给 3。

**【未实测】** 真正从飞书端派一条 ACP 任务（需要在飞书工作区里新建会话、选本地智能体）。本机只验证到「连接器在线 + 引擎本地可执行」。第一次上手请自己派一条 `date && echo OK` 的任务，看到本机时间回显即三层全通。

---

## 6. 故障对照表（先分层，再动手）

| 层 | 症状 | 处理 |
|---|---|---|
| ① 设备 | `axontag: command not found` | 重新执行安装脚本；确认 shell 是否加载了 `~/.local/bin` |
| ① 设备 | 提示设备离线 / No device online | `axontag status` 看进程；`axontag start`；确认联网、未休眠（长任务先 `axontag prevent-sleep on`） |
| ① 设备 | 显示运行中但长连接不在线 | 多为网络/代理；`axontag status` 的「网络代理」段会显示是否读到 `HTTP(S)_PROXY/ALL_PROXY` |
| ② 会话 | 任务跑一会儿报「桌面客户端在任务执行过程中重启」 | 连接器自动更新或崩溃后被 launchd 拉起；等约 30 秒让 AI 重派，反复出现再 `axontag restart` |
| ② 会话 | `axontag logs` 里反复重连 | 先排除网络；仍异常时 `axontag update` 升到最新（实测本机已是最新 0.2.83） |
| ③ 引擎 | `Claude Code: 未安装` | 按 4.3 装官方 Claude Code 并登录；装到别处要设 `CLAUDE_CODE_EXECUTABLE` |
| ③ 引擎 | `detect` 报「需要修复 N 项」 | 直接照它给的命令执行，再跑一次 detect |
| ③ 引擎 | 引擎能选中，任务报 401/403/未登录 | 回该引擎客户端重新登录（`codex login` / `traecli.orig login` / `claude`），**不要动连接器** |
| ③ 引擎 | 模型探测失败但 CLI 在 | 读 `~/.anyclaw/acp-agents/<引擎>/models.json` 的 `status`/`error`，错误原文一般就是根因（如企业座位过期、适配器版本不匹配） |
| ③ 引擎 | 新建会话直接失败 | 先 `axontag local-agent detect`：本机实测「Claude Code 未安装」时，入口照常显示但会话必失败 |
| ③ 引擎 | 引擎依赖 Node，报版本/找不到 node | 确认 `node -v` ≥ 20（CodeM 明确要 20.10.0+），必要时把 nvm 的 node 目录放到 PATH 前面 |
| 兜底 | 以上都不是 | `axontag logs` + `~/Library/Logs/DiagnosticReports/`（搜 axontag） |

---

## 7. 安全红线

1. **生产只读**：连接器以当前登录用户权限常驻，能读写本机任何你有权访问的东西。任务书里涉及生产库/线上环境一律只读，写操作要有明确授权。
2. **授权范围**：只用 `axontag auth login` 授权给自己实际使用的飞书账号；多人共用一台机器时别共享认证缓存（`~/Library/Application Support/axontag`）。
3. **凭证不进日志/提交**：引擎密钥（`GITLAB_TOKEN`、云厂商 SecretKey、`OPENAPI_KEY` 等）只放钥匙串或环境变量，不进任务书、不进 `git commit`、不进 `axontag logs` 里可读的位置。
4. **不在聊天里贴明文密钥**：包括给 AI 员工的对话，也包括 `bash -s <KEY>` 这种把密钥写进 shell 历史的用法。
5. **引擎账号=你的身份**：引擎跑出来的提交、推送、接口调用都算在你头上，提交前自己看 diff。
6. 离开电脑锁屏；共用机器上 `axontag stop` 比"关掉飞书"更彻底。

---

## 8. 本文没实测的部分（如实清单）

| 项 | 原因 |
|---|---|
| Claude Code 安装与首次登录 | 会在用户机器上新装软件，未擅自执行；只有官方入口与 detect 的提示文本 |
| 从飞书端真正派一条 ACP 任务 | 需要飞书工作区会话，本机只做到「连接器在线 + 引擎可执行」 |
| Windows / Linux 安装 | 本机只有 macOS arm64；脚本头注释声明支持，但未验证 |
| `axontag app`（开发 Agentic App，参数交给平台下发的 `clawapp`） | 与本次搭建无关，未执行 |
| gemini / coco / cursor 的修复 | 只记录 `models.json` 现状，未做任何修复动作 |
| `axontag attach` 交付文件 | 依赖进行中的 ACP 任务，无任务可测 |

以上任一项你要我补测，说一声我再单独跑，不会顺手改环境。
