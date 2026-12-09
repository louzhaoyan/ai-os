# ai-os

> **教一次，每个 AI 员工都会。**
> Teach once — every AI employee on your machine runs it.

[English](./README.en.md)

## 这个项目解决什么问题

今天用 AI 干活有个没人说破的代价：你每换一个 AI 助手——飞书 Tag、Codex、Claude Code、Gemini CLI、Trae、豆包——之前教给它的规矩、工作流、工具用法全部归零。能力被锁死在各家平台的私有配置里，**人被工具牵着走**。

ai-os 把这件事翻过来：方法论、工作流、工具接入全部沉淀成一个**属于你自己的 Git 仓库**。任何 AI 员工 clone 一次、软链安装，就获得完全相同的能力；仓库一更新，所有 AI 员工同时上岗新技能。

> AI 员工是流水的兵，技能仓库是铁打的营盘。

## 为什么说它牛（每条都能在仓库里直接验证）

1. **一次编写，处处运行。** 技能只写"做什么、怎么验收"，不绑定任何厂商；安装器自动适配飞书 Tag、Codex、Claude Code、Gemini CLI、Trae、豆包等不同的技能目录，换引擎不重写。
2. **能力是你的资产，不是平台的赠品。** 新技能一律提 PR、评审合入，任何 AI 都不能私自给自己加技能。换团队、换工具、换公司，仓库跟人走。
3. **安全是出厂设置，不是事后补丁。** 零密钥入库；20 个工具接入每个都带最小权限说明和只读自检脚本；AI 只在你用到某项能力时才要密钥，没装的场景绝不多问一句。
4. **装好就上岗，不靠玄学。** 一条体检命令把命令行工具、凭证、连接状态分成"就绪 / 缺凭证 / 没装工具 / 网络权限问题"四类说人话；onboarding 逐项引导，自检不通过就不许假装可用。
5. **多个 AI 能安全地一起干活。** 内置 ACP 多引擎接入方案和编排工作流：同一仓库同一时刻只有一个写者、任务书自包含、小步提交、结果必须拿运行证据自证。
6. **覆盖研发全链路，按需选装。** coding、bug、api、database、design、prototype、storage 七个场景包，外加 60 个 MIT 协议的上游工程方法技能，只装你要的。

## 适合谁

- 同时使用两个以上 AI 编程助手、不想重复调教的工程师；
- 想把团队的工程规范沉淀成"AI 也必须遵守"的标准目录的技术负责人；
- 要给团队/客户的 AI 员工快速复制一整套能力的人——一个仓库地址就够了。

## 安装（5 步）

```bash
# 1) 拉取仓库
git clone <your-repo-url> ai-os && cd ai-os

# 2) 拉取第三方技能（MIT 的 pstack；coding/bug 场景包引用，建议执行）
./third_party/fetch-pstack.sh

# 3) 先体检，看本机有哪些 AI 员工目录、哪些工具已就绪
./scripts/doctor.sh

# 4) 安装：交互式勾选场景包，自动软链到探测到的 AI 员工技能目录
./install.sh
#   非交互：./install.sh --profile coding,bug
#   全装：  ./install.sh --all
#   只预览：./install.sh --dry-run

# 5) 对你的 AI 员工说：读取 onboarding 技能完成初始化
#    它会按已装场景包引导你配置所需接入，配好后用 check.sh 逐个验证
```

完整安装说明（前置条件、参数、更新、卸载、Windows/Linux 说明）：
[安装指南（中文）](docs/installation.zh-CN.md) · [Installation (English)](docs/installation.en.md)

安装只做**软链**（不复制），仓库 `git pull` 后所有 AI 员工即时获得更新。

## 文档

- [安装指南（中文）](docs/installation.zh-CN.md) / [Installation (English)](docs/installation.en.md)
- [飞书 AI 员工初始化指南（中文）](docs/feishu-agent-onboarding.zh-CN.md) / [English](docs/feishu-agent-onboarding.en.md)
- [ACP 多引擎搭建（中文）](docs/acp-multi-agent-setup.zh-CN.md) / [English](docs/acp-multi-agent-setup.en.md)
- [从零搭建 ACP 多 AI 环境（给同事，全命令实测）](playbooks/acp-multi-ai-setup-for-others.md)
- 接入包逐个配置与自检：见 [integrations/README.md](integrations/README.md)（20 个工具，每个含 `manifest.yaml` / `SETUP.md` / `check.sh`）

## 场景包（bundles）

| 包 | 适用场景 | 需要接入的工具（按需配置，不装不问） |
|---|---|---|
| `coding` | 日常编码、提交、重构、自测、ACP 多引擎编排 | 飞书 ACP 连接器 axontag（可选）+ GitHub / GitLab / Gitee 令牌（任选其一） |
| `bug` | BUG 排查、日志分析、根因修复、回归 | 日志平台（腾讯云 CLS / 阿里 SLS / Sentry 任选）+ 工单系统（TAPD / Jira 任选） |
| `api` | 接口调试、OpenAPI 探索、Webhook 接入 | Apifox / Postman 令牌或 OpenAPI 文档地址 |
| `database` | SQL 评审、安全变更、数据核对 | 数据库连接串（默认强制只读账号） |
| `design` | 设计稿走查、UI 还原度核对 | Figma 令牌或 MasterGo MCP |
| `prototype` | 原型转需求、转测试用例 | 墨刀 / Axure / Figma 访问权限 |
| `storage` | 查看各云平台的存储桶与桶内对象 | 亚马逊云 S3 / 阿里云 OSS / 腾讯云 COS（任选，默认只读） |

## 目录结构

```
ai-os/
  skills/          原创通用技能（每个一个文件夹：SKILL.md + 可选 scripts/references）
  playbooks/       多步工作流剧本（带 frontmatter 的 Markdown，如真机测试流、多 AI 编排）
  bundles/         场景包清单（YAML：引用哪些 skills + integrations）
  integrations/    20 个外部工具接入包：申请教程、最小权限、只读自检、引导话术
  onboarding/      AI 员工首次启动引导（自检 → 按需索要密钥 → 验证）
  third_party/     第三方技能（MIT 的 pstack，脚本拉取，保留 LICENSE）
  adapters/        各 AI 员工的技能目录映射表
  scripts/doctor.sh  环境体检
  install.sh       安装器（软链分发，支持选装/预览/卸载）
```

## 设计铁律

1. **引擎中立**：SKILL.md 只写"做什么、怎么验收"，不绑定任何平台或 CLI；平台差异写进 `integrations/` 与 `adapters/`。
2. **轻装**：AI 默认只读技能的 name + description，正文按需加载；单个技能超过 300 行先考虑拆分。
3. **零密钥入库**：所有凭证只存系统钥匙串、环境变量或 MCP 配置；仓库永不接收明文令牌。
4. **最小权限**：每个集成只申请完成工作所必需的权限范围，并写明轮换方式。
5. **说真话**：自检失败就是失败，不把"没配"说成"可用"，也不把"网络挂了"说成"没配置"。

## 新增技能

1. 复制 `skills/` 下任一技能为模板；
2. `SKILL.md` 的 frontmatter 写清 `name`（ASCII slug）和 `description`（什么情况下使用）；
3. 把技能名加进相关 `bundles/*.yaml`；
4. 提 PR。任何 AI 员工不得私自向用户目录添加技能，一律走本仓库评审。

## 许可证

MIT，见 [LICENSE](LICENSE)。第三方组件位于 `third_party/`，遵循其各自许可证。
