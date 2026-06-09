#!/usr/bin/env bash
# Idempotent health check. Prints the exact line the lesson tells you to expect.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! docker compose ps lab | grep -q "Up"; then
  echo "lab container is not running. Run ./scripts/setup.sh first." >&2
  exit 1
fi

docker compose exec -T lab python - <<'PY'
import pyarrow, duckdb
import pyarrow.parquet.encryption  # confirms the encryption extra is present
assert pyarrow.__version__.startswith("17."), pyarrow.__version__
assert duckdb.__version__.startswith("1."), duckdb.__version__
PY

echo "Parquet Part 2 lab ready: PyArrow 17.x + DuckDB 1.x, scratch at /work and /data"
