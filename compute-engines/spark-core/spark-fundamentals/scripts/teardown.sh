#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose down -v
echo "Spark Fundamentals lab stopped and volumes removed."
