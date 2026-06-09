#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

if [ ! -f data/clicks.jsonl ]; then
  echo "Seeding sample clicks.jsonl..."
  mkdir -p data
  cat > data/clicks.jsonl <<'JSON'
{"userId":"u42","sessionId":"s1","productId":"p101","action":"VIEW","ts":"2026-01-12T09:01:23Z"}
{"userId":"u42","sessionId":"s1","productId":"p101","action":"ADD_CART","ts":"2026-01-12T09:02:11Z"}
{"userId":"u15","sessionId":"s2","productId":"p202","action":"VIEW","ts":"2026-01-12T09:02:14Z"}
{"userId":"u42","sessionId":"s1","productId":"p101","action":"PURCHASE","ts":"2026-01-12T09:04:55Z"}
{"userId":"u88","sessionId":"s3","productId":"p404","action":"VIEW","ts":"2026-01-12T09:05:30Z"}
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
for topic in orders theworldshop.clicks theworldshop.payments theworldshop.inventory; do
  docker compose exec -T kafka kafka-topics.sh \
    --bootstrap-server localhost:9092 \
    --create --if-not-exists \
    --topic "$topic" --partitions 3 --replication-factor 1 >/dev/null || true
done

echo "Lab is up. Run ./scripts/verify.sh"
