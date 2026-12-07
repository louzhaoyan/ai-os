# ai-os

一套**引擎中立**的 AI 员工能力包：把开发工作中常用的方法论技能（skills）、工具接入（integrations）和场景工作流（bundles）做成标准目录，任何 AI 员工——飞书 Tag、Codex、Claude Code、Gemini CLI、Trae、豆包——装上就能获得同一套能力。

> AI 员工是流水的兵，技能仓库是铁打的营盘。

## 30 秒安装

```bash
git clone <your-repo-url> ai-os && cd ai-os
./install.sh                      # 交互式：自动探测本机 AI 员工，勾选场景包
./scripts/doctor.sh               # 体检：CLI、密钥、MCP 哪些就绪
```

非交互：

```bash
./install.sh --profile coding,bug --target ~/.agents/skills
```

安装只做**软链**（不复制），仓库 `git pull` 后所有 AI 员工即时获得更新。

## 文档

- [飞书 AI 员工初始化指南（中文）](docs/feishu-agent-onboarding.zh-CN.md)
- [Feishu AI Agent Setup Guide (English)](docs/feishu-agent-onboarding.en.md)

## 场景包（bundles）

| 包 | 适用场景 | 需要接入的工具（按需配置，不装不问） |
|---|---|---|
| `coding` | 日常编码、提交、重构、自测 | GitHub / GitLab / Gitee 令牌（任选其一） |
| `bug` | BUG 排查、日志分析、根因修复、回归 | 日志平台（腾讯云 CLS / 阿里 SLS / Sentry 任选）+ 工单系统（TAPD / Jira 任选） |
| `api` | 接口调试、OpenAPI 探索、Webhook 接入 | Apifox / Postman 令牌或 OpenAPI 文档地址 |
| `database` | SQL 评审、安全变更、数据核对 | 数据库连接串（默认强制只读账号） |
| `design` | 设计稿走查、UI 还原度核对 | Figma 令牌或 MasterGo MCP |
| `prototype` | 原型转需求、转测试用例 | 墨刀 / Axure / Figma 访问权限 |

## 目录结构

```
ai-os/
  skills/          原创通用技能（每个一个文件夹：SKILL.md + 可选 scripts/references）
  playbooks/       多步工作流剧本（带 frontmatter 的 Markdown，如真机测试流），整体软链到各 AI 员工
  bundles/         场景包清单（YAML：引用哪些 skills + integrations）
  integrations/    外部工具接入包：申请教程、最小权限、检测脚本、给用户的引导话术
  onboarding/      AI 员工首次启动引导技能（自检 → 按需向用户索要密钥 → 验证）
  third_party/     第三方技能（如 MIT 的 pstack），保留上游 LICENSE
  adapters/        各 AI 员工的技能目录映射表
  scripts/doctor   环境体检
  install.sh       安装器
```

## 设计铁律

1. **引擎中立**：SKILL.md 只写"做什么、怎么验收"，不绑定任何平台或 CLI；平台差异写进 `integrations/` 与 `adapters/`。
2. **轻装**：AI 默认只读技能的 name + description，正文按需加载；单个技能超过 300 行先考虑拆分。
3. **零密钥入库**：所有凭证只存系统钥匙串、环境变量或 MCP 配置；仓库永不接收明文令牌。
4. **最小权限**：每个集成只申请完成工作所必需的权限范围，并写明轮换方式。

## 新增技能

1. 复制 `skills/` 下任一技能为模板；
2. `SKILL.md` 的 frontmatter 写清 `name`（ASCII slug）和 `description`（什么情况下使用）；
3. 把技能名加进相关 `bundles/*.yaml`；
4. 提 PR。任何 AI 员工不得私自向用户目录添加技能，一律走本仓库评审。

## 许可证

MIT，见 [LICENSE](LICENSE)。第三方组件位于 `third_party/`，遵循其各自许可证。
