#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

if [ ! -f data/orders.jsonl ]; then
  echo "Seeding sample orders.jsonl..."
  mkdir -p data
  cat > data/orders.jsonl <<'JSON'
{"orderId":"o1","userId":"u42","productId":"p101","category":"Electronics","total":249.99,"eventTime":"2026-01-12T09:01:23Z"}
{"orderId":"o2","userId":"u15","productId":"p202","category":"Books","total":19.50,"eventTime":"2026-01-12T09:02:11Z"}
{"orderId":"o3","userId":"u42","productId":"p303","category":"Home","total":79.00,"eventTime":"2026-01-12T09:04:55Z"}
{"orderId":"o4","userId":"u88","productId":"p101","category":"Electronics","total":249.99,"eventTime":"2026-01-12T09:05:30Z"}
{"orderId":"o5","userId":"u15","productId":"p404","category":"Apparel","total":42.00,"eventTime":"2026-01-12T09:08:14Z"}
JSON
fi

docker compose up -d

echo "Waiting for Kafka to be healthy..."
for i in {1..40}; do
  if docker compose ps kafka | grep -q "(healthy)"; then
    break
  fi
  sleep 2
done

echo "Ensuring lesson topics exist (idempotent)..."
for topic in theworldshop.orders theworldshop.payments theworldshop.clicks theworldshop.inventory; do
  docker compose exec -T kafka kafka-topics.sh \
    --bootstrap-server localhost:9092 \
    --create --if-not-exists \
    --topic "$topic" --partitions 3 --replication-factor 1 >/dev/null || true
done

echo "Streaming lab is up. Run ./scripts/verify.sh"
