# Dimensional Modeling Fundamentals - Lab

A local DuckDB sandbox for building star schemas from messy, normalized retail source data (TheWorldShop). No warehouse, no cloud account.

Datasets mounted read-only at `/seed` inside the container:

- `raw_customers.csv`
- `raw_products.csv`
- `raw_dates.csv`
- `raw_orders.csv`

`verify.sh` should print: `Dimensional Modeling Fundamentals lab ready: 4 raw tables, 4200 orders in DuckDB`

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 2 GB free for Docker | 4 GB |
| Disk | 1 GB free | 2 GB |
| CPU | 2 vCPU | 2 vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

The lab is a single DuckDB container (embedded engine, no host ports). The
seed CSVs are committed under `data/` and generated deterministically by
`../_gen_seed.py`, so no network is needed at bring-up after the image builds.

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

Open an interactive DuckDB shell against the seed data:

```bash
docker compose exec duckdb duckdb
-- then, inside DuckDB:
-- SELECT * FROM read_csv('/seed/raw_orders.csv', header=true) LIMIT 5;
```

## Tear-down

```bash
./scripts/teardown.sh
```

Removes the container and the `work/` scratch volume. The committed `data/`
CSVs are left untouched, so re-running `setup.sh` is a clean slate.
