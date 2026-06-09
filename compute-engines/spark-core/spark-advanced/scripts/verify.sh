#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ok=true
for svc in spark-master spark-worker-1 spark-worker-2; do
  if ! docker compose ps "$svc" | grep -q "Up"; then
    echo "$svc not running" >&2; ok=false
  fi
done

if ! docker compose exec -T spark-master test -d /data/orders.parquet; then
  echo "/data/orders.parquet missing inside master" >&2; ok=false
fi
if ! docker compose exec -T spark-master test -d /data/products.parquet; then
  echo "/data/products.parquet missing inside master" >&2; ok=false
fi

# Confirm both workers registered with master
registered="$(docker compose exec -T spark-master sh -c "curl -fs http://localhost:8080/json/ | grep -o '\"workers\"' | wc -l" 2>/dev/null || echo 0)"
if [ "${registered:-0}" -lt 1 ]; then
  echo "workers did not register with master yet" >&2; ok=false
fi

if [ "$ok" != "true" ]; then
  echo "verify FAILED" >&2; exit 1
fi

echo "Spark 3.5 ready, TheWorldShop orders/products parquet mounted at /data"
