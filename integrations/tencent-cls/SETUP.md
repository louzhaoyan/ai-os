# 接入腾讯云 CLS 日志服务

## 什么时候需要

BUG 维护场景包要查线上日志（SearchLog）时。

## 申请入口

1. 腾讯云控制台 → 访问管理 → 用户 → 新建子用户（或给现有子用户）；
2. 策略只勾 **QcloudCLSReadOnlyAccess**（只读）。严禁直接使用主账号密钥；
3. 生成 SecretId / SecretKey，建议 90 天轮换。

## AI 对用户的标准话术

> 查日志需要腾讯云的只读密钥。请在访问管理里给子用户绑定 QcloudCLSReadOnlyAccess（只读），不要用主账号密钥。拿到 SecretId/SecretKey 后，请在本机终端执行 `tccli configure` 自行登录，密钥不经过聊天、不落仓库。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：`pip install tccli && tccli configure`（凭证由 tccli 自己管理，自检直接读取）；
2. 环境变量：`TENCENTCLOUD_SECRET_ID`、`TENCENTCLOUD_SECRET_KEY`、`TENCENTCLOUD_REGION`。

## 验证

```bash
./integrations/tencent-cls/check.sh ap-beijing
```

期望输出 `TENCENT-CLS 就绪（region=ap-beijing）`，退出码 0。自检实际调用的是只读接口 `tccli cls DescribeTopics --Limit 1`。

## 常见故障

| 自检输出 | 退出码 | 含义 | 处理 |
|---|---|---|---|
| `未安装 tccli` | 3 | 缺 CLI（可忽略，装了就消） | `pip install tccli && tccli configure` |
| `密钥无效或过期`（含 `AuthFailure`/`SecretId`/`signature`） | 2 | 凭证错、过期，或子用户没绑策略 | 重新 `tccli configure`；确认子用户绑的是 `QcloudCLSReadOnlyAccess`；确认不是被禁用的主账号密钥 |
| `检测失败`（其他文本） | 4 | 区域不匹配、资源不存在、网络或权限问题 | 换日志集所在地域重试（如 `ap-shanghai`、`ap-guangzhou`）；确认该地域确实有日志集；公司网络需放通腾讯云 API |
| 自检通过但查不到业务日志 | 0 | 认证没问题，是查询范围问题 | 先 `tccli cls DescribeTopics --region <r>` 列出主题，再按主题/时间窗检索；日志可能落在别的账号或别的 region |

注意：`region` 优先取第一个参数，其次 `TENCENTCLOUD_REGION`，都没给才回落 `ap-beijing`——地域填错会表现为「检测失败」而不是「缺凭证」，别误判成没配。
