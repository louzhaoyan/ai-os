---
name: git-commit
description: 编写规范的 Git 提交信息；当用户要求提交代码或拟定 commit message 时使用。
---

# Git Commit

- 用户明确给了提交信息时，原样使用用户内容。
- 默认用中文写较详细的提交信息。标题格式 `<type>: 中文标题`，type 按 Conventional Commits 选择：`feat`、`fix`、`docs`、`style`、`refactor`、`perf`、`test`、`build`、`ci`、`chore`、`revert`。
- 正文用简洁中文分点写清：主要改动、接口或交互变化、实际执行过的验证；不编造验证结果，没跑过就不写。
