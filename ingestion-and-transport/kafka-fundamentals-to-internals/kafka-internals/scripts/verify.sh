#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ok=true

for svc in kafka-1 kafka-2 kafka-3 kafka-ui; do
  if ! docker compose ps "$svc" | grep -q "Up"; then
    echo "$svc not running" >&2; ok=false
  fi
done

# All three brokers should answer
for b in kafka-1 kafka-2 kafka-3; do
  if ! docker compose exec -T "$b" kafka-topics.sh --bootstrap-server localhost:9092 --list >/dev/null 2>&1; then
    echo "$b not answering on :9092" >&2; ok=false
  fi
done

# JMX exporters should answer
for port in "${JMX1_PORT:-7071}" "${JMX2_PORT:-7072}" "${JMX3_PORT:-7073}"; do
  if ! curl -fs "http://localhost:${port}/metrics" >/dev/null 2>&1; then
    echo "JMX exporter on :$port not answering" >&2; ok=false
  fi
done

# Exactly one active controller
active=$(curl -fs "http://localhost:${JMX1_PORT:-7071}/metrics" 2>/dev/null | grep -E "^kafka_controller_active " | awk '{print $2}' | tr -d '.0' || echo "")
active_count=0
for port in "${JMX1_PORT:-7071}" "${JMX2_PORT:-7072}" "${JMX3_PORT:-7073}"; do
  v=$(curl -fs "http://localhost:${port}/metrics" 2>/dev/null | grep -E "^kafka_controller_active " | awk '{print $2}' | awk -F. '{print $1}')
  [ "${v:-0}" = "1" ] && active_count=$((active_count + 1))
done
if [ "$active_count" -ne 1 ]; then
  echo "expected exactly 1 active controller, found $active_count" >&2; ok=false
fi

if [ "$ok" != "true" ]; then
  echo "verify FAILED" >&2; exit 1
fi

echo "Kafka 3.7 ready (3 brokers, KRaft controller), JMX exporters on :7071-7073, kafka-ui on :8082"
