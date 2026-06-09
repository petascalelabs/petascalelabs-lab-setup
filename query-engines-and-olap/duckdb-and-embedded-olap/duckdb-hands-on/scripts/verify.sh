#!/usr/bin/env bash
# Idempotent health check. Prints the exact line Lesson 1 tells you to expect.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! docker compose ps lab | grep -q "Up"; then
  echo "lab container is not running. Run ./scripts/setup.sh first." >&2
  exit 1
fi

# 1. Engine + local Parquet
docker compose exec -T lab duckdb -c \
  "SELECT count(*) AS orders FROM './data/orders.parquet';" >/dev/null

# 2. CSV path (Lesson 5)
docker compose exec -T lab duckdb -c \
  "SELECT count(*) FROM read_csv('./data/refunds.csv');" >/dev/null

# 3. S3 via MinIO (Lessons 5/12/14)
docker compose exec -T lab duckdb -c \
  "SELECT count(*) FROM 's3://tws/orders/2026-03/*.parquet';" >/dev/null

# 4. Postgres federation (Lesson 9)
docker compose exec -T lab duckdb -c \
  "ATTACH 'host=postgres user=postgres password=postgres dbname=tws' AS pg (TYPE postgres);
   SELECT count(*) FROM pg.public.customers;" >/dev/null

# 5. Iceberg (Lesson 6) - warn only, it's version-sensitive
if docker compose exec -T lab duckdb -c \
     "SELECT count(*) FROM iceberg_scan('./data/warehouse/orders');" >/dev/null 2>&1; then
  ICE="Iceberg OK"
else
  ICE="Iceberg NOT ready (Lesson 6 only; see README)"
fi

echo "DuckDB 1.x ready, sample orders.parquet mounted at ./data/orders.parquet"
echo "  [checks] local Parquet OK | CSV OK | s3://tws OK | Postgres OK | ${ICE}"
