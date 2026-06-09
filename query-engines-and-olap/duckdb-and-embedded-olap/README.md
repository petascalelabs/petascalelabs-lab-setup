# DuckDB & Embedded OLAP Track

One course lab:

- `duckdb-hands-on/` — DuckDB CLI + Python (Polars/pandas/PyArrow/pyiceberg),
  plus Postgres (for the Lesson 9 federation join) and MinIO (so the
  `s3://tws/...` examples in Lessons 5/12/14 actually run). One idempotent
  `gen_data.py` seeds synthetic TheWorldShop data to local files, MinIO,
  Postgres, and an Iceberg table.

The course README documents prerequisites and bring-up.
