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
chk "products" "SELECT COUNT(*) FROM read_csv('/seed/raw_products.csv', header=true)" "120"
chk "orders" "SELECT COUNT(*) FROM read_csv('/seed/raw_orders.csv', header=true)" "4200"
chk "dates" "SELECT COUNT(*) FROM read_csv('/seed/raw_dates.csv', header=true)" "546"

if [ "$ok" != "true" ]; then echo "verify FAILED" >&2; exit 1; fi
echo "Dimensional Modeling Fundamentals lab ready: 4 raw tables, 4200 orders in DuckDB"
