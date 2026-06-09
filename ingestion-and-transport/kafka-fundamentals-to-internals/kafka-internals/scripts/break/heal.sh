#!/usr/bin/env bash
# Remove all injected iptables OUTPUT rules from every broker.
set -euo pipefail
cd "$(dirname "$0")/../.."

for b in kafka-1 kafka-2 kafka-3; do
  docker compose exec -T "$b" sh -c "iptables -F OUTPUT 2>/dev/null || true"
done
echo "Network healed across all brokers."
