#!/usr/bin/env bash
# Clean shutdown: stop containers, remove volumes, clear generated data.
set -euo pipefail
cd "$(dirname "$0")/.."

docker compose down -v

# Remove generated data but keep data/README.md provenance note.
find data -mindepth 1 -not -name "README.md" -delete 2>/dev/null || true
rm -rf out
echo "DuckDB Hands-On lab stopped, volumes removed, generated data cleared."
