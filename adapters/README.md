# adapters — AI 员工技能目录映射

install.sh 自动探测以下目录；同一技能以软链形式存在于各目录，仓库更新全部即时生效。

| AI 员工 / 引擎 | 技能目录 |
|---|---|
| 通用 Agents 约定（豆包 CLI、Trae CLI 等） | `~/.agents/skills` |
| OpenAI Codex CLI | `~/.codex/skills` |
| Claude Code | `~/.claude/skills` |
| Gemini CLI | `~/.gemini/skills` |
| Trae | `~/.trae/skills` |
| 飞书 Tag（Agent Employee） | `<workspace>/.user_skills`（由 Tag 运行环境提供，安装时用 --target 显式指定） |

说明：

- 目录不存在时 installer 默认跳过并提示，可用 `--create` 自动创建；
- 同名技能已存在（非软链）时不覆盖，打印冲突让用户决策；
- 安装记录写入 `.ai-os-installed.json`（已在 .gitignore），便于重复安装与卸载。
