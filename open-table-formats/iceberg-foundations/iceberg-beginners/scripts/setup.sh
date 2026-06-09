#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

mkdir -p warehouse notebooks

docker compose up -d

echo "Waiting for REST catalog to be healthy..."
for i in {1..40}; do
  if docker compose ps rest-catalog | grep -q "(healthy)"; then
    echo "Lab is up. Run ./scripts/verify.sh"
    exit 0
  fi
  sleep 2
done

echo "REST catalog did not report healthy in 80s. Run 'docker compose logs rest-catalog' to debug." >&2
exit 1
