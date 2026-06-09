# Datasets — Apache Iceberg: Beginners

This lab is metadata-driven, not dataset-driven. The hands-on lesson
(`07-your-first-iceberg-table-with-spark`) generates rows inline with
PySpark `Row(...)` literals and persists them through Iceberg writes,
so there's no static seed file to ship.

If a future lesson needs a seed dataset, add it here with provenance and
license. The MinIO bucket `theworldshop` is reserved for the lab and is
re-created idempotently on every `setup.sh` run.
