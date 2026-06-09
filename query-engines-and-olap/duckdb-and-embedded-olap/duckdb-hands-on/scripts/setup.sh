#!/usr/bin/env bash
# Idempotent bring-up for the DuckDB Hands-On lab. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

mkdir -p data out

echo "Building the lab image (first run downloads the DuckDB CLI + Python libs)..."
docker compose build lab

echo "Starting postgres, minio, and the lab container..."
docker compose up -d

echo "Waiting for the lab container to report healthy..."
for _ in $(seq 1 36); do
  if docker compose ps lab | grep -q "(healthy)"; then
    break
  fi
  sleep 3
done
if ! docker compose ps lab | grep -q "(healthy)"; then
  echo "Lab did not report healthy. Try 'docker compose logs lab' to debug." >&2
  exit 1
fi

echo "Seeding datasets (synthetic TheWorldShop data, to local + MinIO + Postgres + Iceberg)..."
# shellcheck disable=SC1091
FORCE_REGEN="$(grep -E '^FORCE_REGEN=' .env | cut -d= -f2 || echo 0)"
docker compose exec -T -e FORCE_REGEN="${FORCE_REGEN:-0}" lab python /lab/scripts/gen_data.py

echo
echo "Setup complete. Run ./scripts/verify.sh"
