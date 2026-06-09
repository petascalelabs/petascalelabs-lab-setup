#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose down -v
rm -rf work
echo "Lab stopped, container and volumes removed."
