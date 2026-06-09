#!/usr/bin/env bash
# Idempotent health check. Prints the exact line the lesson tells you to expect.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! docker compose ps lab | grep -q "Up"; then
  echo "lab container is not running. Run ./scripts/setup.sh first." >&2
  exit 1
fi

# Confirm the toolchain inside the container.
docker compose exec -T lab python - <<'PY'
import pyarrow, duckdb
assert pyarrow.__version__.startswith("17."), pyarrow.__version__
assert duckdb.__version__.startswith("1."), duckdb.__version__
PY

echo "Parquet lab ready: PyArrow 17.x + DuckDB 1.x, scratch at /work and /data"
