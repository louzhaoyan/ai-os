# integrations（外部工具接入包）

每个外部工具一个文件夹，包含三件套：

| 文件 | 作用 |
|---|---|
| `manifest.yaml` | 工具名、能力、需要的 CLI / 凭证类型、最小权限、检测方式 |
| `SETUP.md` | 申请入口、最小权限说明、AI 向用户开口的标准话术、各操作系统的落盘命令 |
| `check.sh` | 只读自检脚本：退出码 0=就绪，2=缺凭证，3=缺 CLI；禁止任何写操作 |

## 新增接入包清单

已提供样板：`gitlab/`、`tencent-cls/`。规划中：github、gitee、aliyun-sls、sentry、tapd、jira、apifox、postman、mysql-readonly、postgres-readonly、figma、mastergo、modao、axure。

## 规则

- 接入包只描述"如何接入与检测"，绝不内嵌任何令牌；
- 默认申请只读权限；写权限必须在 SETUP.md 中单列风险说明；
- 检测脚本可以被 `scripts/doctor.sh` 批量调用，也可以独立执行。
