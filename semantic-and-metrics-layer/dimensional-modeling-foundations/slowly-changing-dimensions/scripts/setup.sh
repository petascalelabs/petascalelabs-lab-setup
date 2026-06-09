#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] || { cp .env.example .env; echo "Created .env from .env.example"; }
mkdir -p work

docker compose up -d --build

echo "Waiting for the DuckDB container to report healthy..."
for i in $(seq 1 30); do
  if docker compose ps duckdb 2>/dev/null | grep -q "healthy"; then
    echo "Lab is up. Run ./scripts/verify.sh"
    exit 0
  fi
  sleep 2
done

echo "DuckDB container did not become healthy in ~60s. Debug with: docker compose logs duckdb" >&2
exit 1
