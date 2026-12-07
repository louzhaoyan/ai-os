# 接入 PostgreSQL（只读）

## 用途

只读查询数据、对账、复现问题；默认禁止任何写操作

## 申请入口

DBA 开只读角色（GRANT SELECT），来源 IP 加白

## 最小权限

只读角色（自检会验证不含写权限）

## AI 对用户的标准话术

> 要使用「PostgreSQL（只读）」能力，需要一次接入：DBA 开只读角色（GRANT SELECT），来源 IP 加白；权限只要只读角色（自检会验证不含写权限）就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：psql（libpq）；也可用 ~/.pgpass 免密；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.postgres-readonly-host -w   # PGHOST：主机
security add-generic-password -a "$USER" -s ai-os.postgres-readonly-port -w   # PGPORT：端口
security add-generic-password -a "$USER" -s ai-os.postgres-readonly-user -w   # PGUSER：只读用户
security add-generic-password -a "$USER" -s ai-os.postgres-readonly-pwd -w   # PGPASSWORD：密码
security add-generic-password -a "$USER" -s ai-os.postgres-readonly-db -w   # PGDATABASE：库名
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export PGHOST=...   # 主机
export PGPORT=...   # 端口
export PGUSER=...   # 只读用户
export PGPASSWORD=...   # 密码
export PGDATABASE=...   # 库名
```

## 验证

```bash
./integrations/postgres-readonly/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
