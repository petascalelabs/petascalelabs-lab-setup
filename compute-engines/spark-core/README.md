# Spark Core Track

Labs for the three Spark courses on `data-learning`:

- `spark-fundamentals/` — single-node Spark 3.5 + sample CSV
- `spark-streaming/` — Spark 3.5 + single-broker Kafka + netcat helper
- `spark-advanced/` — Spark 3.5 standalone cluster (1 master + 2 workers) +
  TheWorldShop parquet datasets

The Docker images are pinned to Spark 3.5 across all three so a learner can
reuse the same base image. Each course's `docker-compose.yml` is otherwise
standalone — `setup.sh` in one course does not affect another.
