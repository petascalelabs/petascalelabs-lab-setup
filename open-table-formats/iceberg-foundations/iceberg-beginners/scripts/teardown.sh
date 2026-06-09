#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose down -v
rm -rf warehouse
echo "Iceberg Beginners lab stopped, volumes removed, warehouse cleared."
