#!/usr/bin/env bash
# MySQL（只读） 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.mysql-readonly-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

if ! command -v mysql >/dev/null 2>&1 && ! command -v mariadb >/dev/null 2>&1; then echo "MYSQL 未装客户端（mysql-client）"; exit 3; fi
BIN=$(command -v mysql || command -v mariadb)
host="$(cred MYSQL_HOST host)"; port="$(cred MYSQL_PORT port)"; port="${port:-3306}"
user="$(cred MYSQL_USER user)"; pwd="$(cred MYSQL_PWD pwd)"; db="$(cred MYSQL_DB db)"
have_cfg=0; [ -f "$HOME/.my.cnf" ] && have_cfg=1
if [ "$have_cfg" = 0 ] && [ -z "$host" ]; then echo "MYSQL 未配置（钥匙串 ai-os.mysql-* 或 ~/.my.cnf 只读账号）"; exit 2; fi
export MYSQL_PWD="$pwd"
args=(--batch --skip-column-names --connect-timeout=5 -h "${host:-127.0.0.1}" -P "$port")
[ -n "$user" ] && args+=(-u "$user"); [ -n "$db" ] && args+=("$db")
if ! "$BIN" "${args[@]}" -e "SELECT 1" >/dev/null 2>&1; then echo "MYSQL 连接失败（网络、账号或来源 IP 白名单问题）"; exit 4; fi
grants=$("$BIN" "${args[@]}" -e "SHOW GRANTS" 2>/dev/null)
if echo "$grants" | grep -qiE 'ALL PRIVILEGES|INSERT|UPDATE|DELETE|CREATE|DROP|ALTER'; then
  echo "MYSQL 连通，但账号有写权限，违反只读约定，请换只读账号"; exit 2
fi
echo "MYSQL 就绪（${host:-127.0.0.1}:$port，只读）"; exit 0
