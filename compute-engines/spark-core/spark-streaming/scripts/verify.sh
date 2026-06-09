#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ok=true

if ! docker compose ps spark | grep -q "Up"; then
  echo "spark container not running" >&2; ok=false
fi
if ! docker compose ps kafka | grep -q "Up"; then
  echo "kafka container not running" >&2; ok=false
fi
if ! docker compose ps netcat | grep -q "Up"; then
  echo "netcat container not running" >&2; ok=false
fi

if ! docker compose exec -T kafka kafka-topics.sh --bootstrap-server localhost:9092 --list >/dev/null 2>&1; then
  echo "kafka broker not answering on kafka:9092" >&2; ok=false
fi

if ! docker compose exec -T spark test -f /data/orders.jsonl; then
  echo "orders.jsonl not mounted at /data/orders.jsonl" >&2; ok=false
fi

if [ "$ok" != "true" ]; then
  echo "verify FAILED" >&2; exit 1
fi

echo "Spark 3.5 ready, Kafka broker reachable on kafka:9092, netcat helper on :9999"
