#!/usr/bin/env bash
# Idempotent bring-up for the Parquet Part 1 lab. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

mkdir -p work data

docker compose build
docker compose up -d lab

echo "Waiting for the lab container to report healthy..."
for _ in $(seq 1 24); do
  if docker compose ps lab | grep -q "(healthy)"; then
    echo "Lab is up. Run ./scripts/verify.sh"
    exit 0
  fi
  sleep 2
done

echo "Lab did not report healthy in ~48s. Try 'docker compose logs lab' to debug." >&2
exit 1
