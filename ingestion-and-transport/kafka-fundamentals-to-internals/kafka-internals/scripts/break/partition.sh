#!/usr/bin/env bash
# Block network traffic between broker A and broker B using iptables inside
# the broker containers. Reciprocal: blocks both directions.
set -euo pipefail
A="${1:-}"
B="${2:-}"
if [[ ! "$A" =~ ^[1-3]$ || ! "$B" =~ ^[1-3]$ || "$A" = "$B" ]]; then
  echo "usage: $0 <A> <B>  (A and B in 1..3, distinct)" >&2; exit 1
fi
cd "$(dirname "$0")/../.."

apply() {
  local from="$1" to="$2"
  docker compose exec -T "kafka-$from" sh -c \
    "iptables -A OUTPUT -d kafka-$to -j DROP 2>/dev/null || \
     (apk add --no-cache iptables >/dev/null 2>&1 && iptables -A OUTPUT -d kafka-$to -j DROP)"
}
apply "$A" "$B"
apply "$B" "$A"
echo "Network partitioned: kafka-$A <-X-> kafka-$B"
