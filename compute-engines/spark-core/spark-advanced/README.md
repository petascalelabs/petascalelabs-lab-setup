# Spark Advanced Internals — Lab

What this lab gives you:

- A Spark 3.5 standalone cluster: 1 master + 2 workers (so partition counts,
  task scheduling, and DAG behavior are realistic, not local-mode artifacts)
- TheWorldShop seed datasets at `/data/orders.parquet` and
  `/data/products.parquet` inside each worker
- Spark Master UI on `http://localhost:8080`, application UI on `:4040`

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 6 GB free for Docker | 10 GB |
| Disk | 5 GB free | 8 GB |
| CPU | 4 vCPU | 6+ vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

Two workers + a master will use roughly 4–5 GB at rest. If Docker is
configured below 6 GB, expect worker eviction during shuffles in the
later lessons (Adaptive Query Execution, skew-join chapters).

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print: `Spark 3.5 ready, TheWorldShop orders/products parquet mounted at /data`

## Tear-down

```bash
./scripts/teardown.sh
```
