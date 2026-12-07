# third_party — 第三方技能

第三方技能不直接提交到本仓库，通过来源信息 + 拉取脚本安装，始终保留上游版权声明。

## pstack（MIT）

- 上游：Cursor 官方插件 pstack（github.com/cursor/plugins/tree/main/pstack）
- 作者：Lauren Tan，许可证：MIT（见拉取后的 LICENSE）
- 内容：严谨编码工作流技能包（TDD、影响面分析、对抗评审、并行探索、验证后交付等约 58 个）

### 安装

```bash
./fetch-pstack.sh        # 从上游拉取到 third_party/pstack/
./install.sh --profile coding,bug   # bundles 中的 pstack-* 技能此时生效
```

### 使用约定

- 上游技能若与本仓库自有规则冲突：安全规则 > 本仓库规则 > 上游默认做法；
- 上游绑定 Cursor/Grok 的子代理、模型选择、hook 等机制，在其他 AI 员工中按各引擎能力降级执行，并在报告中注明退化；
- 再次分发时保留 MIT LICENSE 与 Copyright 声明。
