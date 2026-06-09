#!/usr/bin/env bash
# Clean shutdown: stop containers, remove volumes, clear generated scratch.
set -euo pipefail
cd "$(dirname "$0")/.."

docker compose down -v
find data -type f ! -name "README.md" -delete 2>/dev/null || true
rm -rf work
echo "Parquet Part 2 lab stopped, volumes removed, scratch cleared."
