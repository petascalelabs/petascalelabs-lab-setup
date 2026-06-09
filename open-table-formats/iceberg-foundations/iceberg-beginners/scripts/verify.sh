#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ok=true
for svc in rest-catalog minio spark; do
  if ! docker compose ps "$svc" | grep -q "Up"; then
    echo "$svc not running" >&2; ok=false
  fi
done

if ! curl -fs "http://localhost:${REST_PORT:-8181}/v1/config" >/dev/null 2>&1; then
  echo "Iceberg REST catalog not answering on :${REST_PORT:-8181}" >&2; ok=false
fi

if ! curl -fs "http://localhost:${MINIO_API_PORT:-9000}/minio/health/ready" >/dev/null 2>&1; then
  echo "MinIO not answering on :${MINIO_API_PORT:-9000}" >&2; ok=false
fi

if ! docker compose exec -T spark test -f /opt/spark/bin/spark-sql; then
  echo "Spark not usable inside container" >&2; ok=false
fi

if [ "$ok" != "true" ]; then
  echo "verify FAILED" >&2; exit 1
fi

echo "Iceberg 1.9 + Spark 3.5 ready, REST catalog on :8181, warehouse at /warehouse"
