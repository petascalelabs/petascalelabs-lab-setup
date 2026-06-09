#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

# Download JMX Prometheus javaagent if missing (small dep, single jar).
if [ ! -f jmx/jmx_prometheus_javaagent.jar ]; then
  echo "Downloading jmx_prometheus_javaagent..."
  mkdir -p jmx
  curl -fsSL \
    "https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/0.20.0/jmx_prometheus_javaagent-0.20.0.jar" \
    -o jmx/jmx_prometheus_javaagent.jar
fi

docker compose up -d

echo "Waiting for all 3 brokers to be healthy..."
for i in {1..60}; do
  healthy=0
  for b in kafka-1 kafka-2 kafka-3; do
    if docker compose ps "$b" | grep -q "(healthy)"; then
      healthy=$((healthy + 1))
    fi
  done
  if [ "$healthy" -eq 3 ]; then
    break
  fi
  sleep 2
done

echo "Ensuring lesson topics exist (rf=3, idempotent)..."
for topic in orders theworldshop.clicks theworldshop.payments compacted-users; do
  cleanup=""
  [ "$topic" = "compacted-users" ] && cleanup="--config cleanup.policy=compact"
  docker compose exec -T kafka-1 kafka-topics.sh \
    --bootstrap-server kafka-1:9092 \
    --create --if-not-exists \
    --topic "$topic" --partitions 6 --replication-factor 3 \
    $cleanup >/dev/null || true
done

echo "Cluster is up. Run ./scripts/verify.sh"
