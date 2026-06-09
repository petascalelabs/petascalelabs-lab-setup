# Datasets — Parquet, Part 2

This lab ships no static datasets. Each lesson generates its own data at
runtime with PyArrow and NumPy (predicate-pushdown benchmark tables, an
encrypted employees table). Generated `.parquet` files land here when you run a
lesson script and are cleared by `scripts/teardown.sh`.

The encryption lab uses an in-memory KMS defined inside the lesson script, so
no real key-management service or secret is needed or stored. All data is
synthetic; do not commit production data or real keys.
