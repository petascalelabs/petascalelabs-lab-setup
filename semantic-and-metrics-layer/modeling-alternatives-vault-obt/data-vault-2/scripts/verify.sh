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
chk "crm_contacts" "SELECT COUNT(*) FROM read_csv('/seed/raw_crm_contacts.csv', header=true)" "620"
chk "crm_accounts" "SELECT COUNT(*) FROM read_csv('/seed/raw_crm_accounts.csv', header=true)" "410"

if [ "$ok" != "true" ]; then echo "verify FAILED" >&2; exit 1; fi
echo "Data Vault lab ready: 5 raw source tables (orders + CRM) in DuckDB"
