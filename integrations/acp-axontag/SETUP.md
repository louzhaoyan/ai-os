# 接入飞书 ACP 连接器（axontag）

## 它解决什么问题

> 多引擎（Claude Code / Codex / Trae / Kiro / 豆包 CLI）逐个安装、登录与验证的完整步骤：[../../docs/acp-multi-agent-setup.zh-CN.md](../../docs/acp-multi-agent-setup.zh-CN.md)

装上 axontag 后，飞书里的云端 AI 员工可以在**你的电脑**上执行任务：读写本地代码仓库、运行命令、操作模拟器，并通过 ACP（Agent Client Protocol）把任务派给本机安装的编码引擎（Trae、豆包 CLI、Codex、Claude 等）。

## 链路分三层，故障先分层

| 层 | 是什么 | 典型症状 |
|---|---|---|
| 设备连接层 | 电脑联网/不休眠 + axontag 连接器运行 | 提示设备离线、No device online，任务完全派不出去 |
| 会话层 | 连接器与云端的 ACP 长连接 | 任务跑了一会儿失败，报"桌面客户端在任务执行过程中重启"（连接器更新或崩溃后被 launchd 自动拉起） |
| 引擎层 | 本地编码引擎各自的登录态（Trae / 豆包 CLI / Codex / Claude） | 任务能派下去，但引擎报未登录、401/403、认证失败 |

三层现象都像"AI 用不了"，但修法不同，不要一上来就全部重装。

## 安装与授权

```bash
curl -fsSL https://ai.feishu.cn/client/install/axontag.sh | bash
axontag auth login        # 自动打开浏览器完成授权
axontag install           # 安装为 launchd 系统服务（开机自启、异常自动重启）
axontag start
```

日常控制只有三条命令：`axontag start` / `axontag restart` / `axontag stop`。
连接器内置更新器，运行中会自动升级；升级会重启服务，重启窗口内正在执行的任务会失败，等待约 30 秒重派即可。

## AI 对用户的标准话术

> 要让我直接在你电脑上跑代码任务，需要装飞书的本机连接器 axontag：一条命令安装，浏览器授权一次，之后它以系统服务常驻。连接器只负责通道；Trae、豆包、Codex 这些编码引擎的登录是各自独立的，引擎掉登录要回对应客户端重新登录，不用动连接器。

## 症状对照处理

| 症状 | 处理 |
|---|---|
| `axontag: command not found` | 执行上面的安装脚本 |
| 设备离线 | 确认联网、未休眠；`axontag start` |
| 任务中重启报错 | 等 30 秒让 AI 重派；反复出现再 `axontag restart` |
| 引擎 401/403/未登录 | 打开对应引擎客户端重新登录，连接器不用动 |
| 其他情况 | `axontag logs` 看长连接日志；崩溃报告在 `~/Library/Logs/DiagnosticReports/`（搜 axontag） |

## 最小验证（不要拿重要任务试通道）

```bash
axontag --version
ps -eo pid,lstart,command | grep "axontag run" | grep -v grep
launchctl list | grep -i axon
date && echo OK
```

或直接让 AI 执行一句最小任务（如 `date && echo OK && trae --version | head -3`），能返回结果即三层全通。

## 防休眠

长时间任务可开启 `axontag prevent-sleep`，服务运行期间阻止系统空闲休眠。
