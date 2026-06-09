#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

q() { docker compose exec -T duckdb duckdb -noheader -list -c "$1" | tr -d '[:space:]'; }

ok=true
chk() { # name, sql, expected
  got="$(q "$2")"
  if [ "$got" != "$3" ]; then echo "FAIL $1: got '$got' want '$3'" >&2; ok=false;
  else echo "ok   $1 = $got"; fi
}

chk "customers" "SELECT COUNT(*) FROM read_csv('/seed/raw_customers.csv', header=true)" "500"
chk "support" "SELECT COUNT(*) FROM read_csv('/seed/fact_support_ticket.csv', header=true)" "1200"
chk "sessions" "SELECT COUNT(*) FROM read_csv('/seed/fact_web_session.csv', header=true)" "8000"

if [ "$ok" != "true" ]; then echo "verify FAILED" >&2; exit 1; fi
echo "Conformed Dimensions lab ready: base star + 1200 support tickets + 8000 web sessions"
