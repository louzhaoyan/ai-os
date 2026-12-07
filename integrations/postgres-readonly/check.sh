#!/usr/bin/env bash
# PostgreSQL（只读） 只读自检
# 退出码：0=就绪  2=缺凭证/凭证失效/违反只读约定  3=缺 CLI  4=网络或权限等检测失败
set -u
kc() { security find-generic-password -a "$USER" -s "ai-os.postgres-readonly-$1" -w 2>/dev/null; }
cred() { eval "v=\"${!1:-}\""; [ -n "$v" ] || v="$(kc "$2")"; printf '%s' "$v"; }

command -v psql >/dev/null 2>&1 || { echo "POSTGRES 未装 psql"; exit 3; }
host="$(cred PGHOST host)"; port="$(cred PGPORT port)"; user="$(cred PGUSER user)"; pwd="$(cred PGPASSWORD pwd)"
have_cfg=0; [ -f "$HOME/.pgpass" ] && have_cfg=1
if [ "$have_cfg" = 0 ] && [ -z "$host" ]; then echo "POSTGRES 未配置（钥匙串 ai-os.postgres-* 或 ~/.pgpass 只读角色）"; exit 2; fi
export PGHOST="${host:-127.0.0.1}" PGPORT="${port:-5432}"; [ -n "$user" ] && export PGUSER="$user"; export PGPASSWORD="$pwd"
db="$(cred PGDATABASE db)"; [ -n "$db" ] && export PGDATABASE="$db"
export PGCONNECT_TIMEOUT=5
if ! psql -tAc "SELECT 1" >/dev/null 2>&1; then echo "POSTGRES 连接失败（网络、账号或来源 IP 白名单问题）"; exit 4; fi
priv=$(psql -tAc "SELECT string_agg(privilege_type,',') FROM information_schema.role_table_grants WHERE grantee=current_user" 2>/dev/null)
case "$priv" in *INSERT*|*UPDATE*|*DELETE*) echo "POSTGRES 连通，但账号有写权限，请换只读角色"; exit 2;; esac
echo "POSTGRES 就绪（${PGHOST}/${PGUSER:-默认}，只读）"; exit 0
