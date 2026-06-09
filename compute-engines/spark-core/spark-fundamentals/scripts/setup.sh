#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

if [ ! -f data/orders.csv ]; then
  echo "Seeding sample orders.csv..."
  mkdir -p data
  cat > data/orders.csv <<'CSV'
orderId,userId,productId,category,total,eventTime
o1,u42,p101,Electronics,249.99,2026-01-12T09:01:23Z
o2,u15,p202,Books,19.50,2026-01-12T09:02:11Z
o3,u42,p303,Home,79.00,2026-01-12T09:04:55Z
o4,u88,p101,Electronics,249.99,2026-01-12T09:05:30Z
o5,u15,p404,Apparel,42.00,2026-01-12T09:08:14Z
CSV
fi

docker compose up -d
echo "Waiting for Spark to be healthy..."
for i in {1..30}; do
  if docker compose ps spark | grep -q "(healthy)"; then
    echo "Spark is up."
    exit 0
  fi
  sleep 2
done

echo "Spark did not report healthy in 60s. Run 'docker compose logs spark' to debug." >&2
exit 1
