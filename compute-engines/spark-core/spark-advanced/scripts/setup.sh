#!/usr/bin/env bash
# Idempotent bring-up. Safe to re-run.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
fi

# Seed parquet datasets if missing. We use a one-shot Spark container to
# write them so the format is real, not faked with `touch`.
if [ ! -d data/orders.parquet ] || [ ! -d data/products.parquet ]; then
  echo "Seeding TheWorldShop parquet datasets (one-shot pyspark container)..."
  mkdir -p data
  docker run --rm \
    -v "$PWD/data:/out" \
    bitnami/spark:3.5 \
    /opt/bitnami/spark/bin/spark-submit --master "local[*]" /dev/stdin <<'PY'
from pyspark.sql import SparkSession
spark = SparkSession.builder.appName("seed").getOrCreate()
orders = [
  ("o1","u42","p101","Electronics",249.99,"2026-01-12T09:01:23Z"),
  ("o2","u15","p202","Books",19.50,"2026-01-12T09:02:11Z"),
  ("o3","u42","p303","Home",79.00,"2026-01-12T09:04:55Z"),
  ("o4","u88","p101","Electronics",249.99,"2026-01-12T09:05:30Z"),
  ("o5","u15","p404","Apparel",42.00,"2026-01-12T09:08:14Z"),
]
products = [
  ("p101","Wireless Earbuds","Electronics",249.99),
  ("p202","Data Engineering Book","Books",19.50),
  ("p303","Espresso Machine","Home",79.00),
  ("p404","Cotton Tee","Apparel",42.00),
]
ord_cols  = ["orderId","userId","productId","category","total","eventTime"]
prod_cols = ["productId","name","category","basePrice"]
spark.createDataFrame(orders, ord_cols).write.mode("overwrite").parquet("/out/orders.parquet")
spark.createDataFrame(products, prod_cols).write.mode("overwrite").parquet("/out/products.parquet")
spark.stop()
PY
fi

docker compose up -d

echo "Waiting for master to be healthy..."
for i in {1..30}; do
  if docker compose ps spark-master | grep -q "(healthy)"; then
    echo "Cluster up. Master UI at http://localhost:${SPARK_MASTER_UI_PORT:-8080}"
    exit 0
  fi
  sleep 2
done

echo "Master did not report healthy in 60s. Run 'docker compose logs spark-master' to debug." >&2
exit 1
