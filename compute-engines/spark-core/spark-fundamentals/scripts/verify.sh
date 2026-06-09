#!/usr/bin/env bash
# Idempotent health check.
set -euo pipefail

cd "$(dirname "$0")/.."

if ! docker compose ps spark | grep -q "Up"; then
  echo "spark container is not running. Run ./scripts/setup.sh first." >&2
  exit 1
fi

if ! docker compose exec -T spark test -f /data/orders.csv; then
  echo "orders.csv not mounted at /data/orders.csv" >&2
  exit 1
fi

if ! docker compose exec -T spark /opt/bitnami/spark/bin/spark-submit --version >/dev/null 2>&1; then
  echo "spark-submit not runnable in container" >&2
  exit 1
fi

echo "Spark 3.5 ready, sample orders.csv mounted at /data/orders.csv"
