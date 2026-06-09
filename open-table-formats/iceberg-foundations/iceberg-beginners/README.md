# Apache Iceberg: Beginners Guide — Lab

What this lab gives you:

- Spark 3.5 with the Iceberg 1.9 runtime preloaded (no `--packages` needed)
- An Iceberg REST catalog on `http://localhost:8181` backed by a local
  warehouse at `/warehouse` inside the containers (host-mounted to
  `./warehouse/`)
- MinIO (S3-compatible) on `http://localhost:9000` for the optional
  object-store lessons (bucket `theworldshop`, credentials in `.env.example`)
- A PySpark entry point: `docker compose exec spark pyspark` drops you in a
  shell with the catalog pre-configured as `local`

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 6 GB free for Docker | 8 GB |
| Disk | 5 GB free | 8 GB |
| CPU | 2 vCPU | 4 vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print: `Iceberg 1.9 + Spark 3.5 ready, REST catalog on :8181, warehouse at /warehouse`

## Tear-down

```bash
./scripts/teardown.sh
```

Removes containers and named volumes. The host `warehouse/` directory is
removed too (Iceberg metadata + data files), so re-running `setup.sh` gives
you a clean slate.
