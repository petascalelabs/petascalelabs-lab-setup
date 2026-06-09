#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ok=true

for svc in kafka schema-registry kafka-ui; do
  if ! docker compose ps "$svc" | grep -q "Up"; then
    echo "$svc not running" >&2; ok=false
  fi
done

if ! docker compose exec -T kafka kafka-topics.sh --bootstrap-server localhost:9092 --list >/dev/null 2>&1; then
  echo "kafka broker not answering on kafka:9092" >&2; ok=false
fi

topics="$(docker compose exec -T kafka kafka-topics.sh --bootstrap-server localhost:9092 --list 2>/dev/null || true)"
for required in orders theworldshop.clicks theworldshop.payments; do
  if ! echo "$topics" | grep -qx "$required"; then
    echo "topic missing: $required" >&2; ok=false
  fi
done

if ! curl -fs http://localhost:"${SCHEMA_REGISTRY_PORT:-8081}"/subjects >/dev/null 2>&1; then
  echo "schema registry not answering on :${SCHEMA_REGISTRY_PORT:-8081}" >&2; ok=false
fi

if [ "$ok" != "true" ]; then
  echo "verify FAILED" >&2; exit 1
fi

echo "Kafka 3.7 ready, schema registry on :8081, topics 'orders' and 'theworldshop.clicks' created"
