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
chk "orders" "SELECT COUNT(*) FROM read_csv('/seed/raw_orders.csv', header=true)" "4200"
chk "changes" "SELECT COUNT(*) FROM read_csv('/seed/customer_changes.csv', header=true)" "335"

if [ "$ok" != "true" ]; then echo "verify FAILED" >&2; exit 1; fi
echo "SCD lab ready: base star tables + 335 customer change events in DuckDB"
