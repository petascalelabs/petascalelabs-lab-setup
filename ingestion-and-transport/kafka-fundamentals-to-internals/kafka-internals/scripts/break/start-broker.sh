#!/usr/bin/env bash
set -euo pipefail
N="${1:-}"
if [[ ! "$N" =~ ^[1-3]$ ]]; then
  echo "usage: $0 <1|2|3>" >&2; exit 1
fi
cd "$(dirname "$0")/../.."
docker compose start "kafka-$N"
echo "broker $N started"
