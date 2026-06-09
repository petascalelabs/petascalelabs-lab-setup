#!/usr/bin/env bash
# Stop broker N. Use only when a lesson asks you to.
set -euo pipefail
N="${1:-}"
if [[ ! "$N" =~ ^[1-3]$ ]]; then
  echo "usage: $0 <1|2|3>" >&2; exit 1
fi
cd "$(dirname "$0")/../.."
docker compose stop "kafka-$N"
echo "broker $N stopped"
