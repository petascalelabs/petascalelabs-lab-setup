# DuckDB Hands-On - Lab

The lab for the **DuckDB & Embedded OLAP** course (Strata 6.2). It gives you a
real DuckDB engine plus the few external systems the lessons touch, all seeded
with synthetic TheWorldShop data.

What's in the box:

- **`lab`** - Python 3.12 container with the **DuckDB CLI** (pinned 1.3.2) and
  Polars, pandas, PyArrow, pyiceberg. You run lessons here. The whole course
  directory is mounted at `/lab`, so the lessons' `./data/*.parquet` and
  `./out/*` paths resolve as written.
- **`postgres`** - a real Postgres, seeded with `tws.public.customers`, for the
  federation join in **Lesson 9 (Extensions)**.
- **`minio`** - S3-compatible storage holding the same data under
  `s3://tws/...`, so the object-storage examples in **Lessons 5, 12, 14** run
  for real instead of being illustrative.
- **Iceberg** - a region-partitioned `orders` table with two snapshots at
  `./data/warehouse/orders` for **Lesson 6** (time travel).

Quack (**Lesson 11**) installs from `core_nightly` at lesson time; see the note
at the bottom.

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 4 GB free for Docker | 8 GB |
| Disk | 4 GB free | 8 GB |
| CPU | 2 vCPU | 4 vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

First `setup.sh` downloads the DuckDB CLI and Python wheels, so it needs network
once. After that the core lessons run offline (httpfs, iceberg, and postgres
extensions are baked into the image).

## Bring-up

```bash
cp .env.example .env        # setup.sh does this for you if missing
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print:

```
DuckDB 1.x ready, sample orders.parquet mounted at ./data/orders.parquet
  [checks] local Parquet OK | CSV OK | s3://tws OK | Postgres OK | Iceberg OK
```

## Running the lessons

Open an interactive DuckDB shell inside the lab container:

```bash
docker compose exec lab duckdb
```

`.duckdbrc` auto-loads `httpfs` + `iceberg` and the MinIO S3 secret, so both
local and `s3://tws/...` queries work immediately. For a persistent database
(Lesson 8), open a file:

```bash
docker compose exec lab duckdb /lab/theworldshop.duckdb
```

For the Python / Arrow lesson (Lesson 7):

```bash
docker compose exec lab python
```

For the **Lesson 11 (Quack)** two-process demo, open two shells:

```bash
docker compose exec lab duckdb      # terminal 1: the server
docker compose exec lab duckdb      # terminal 2: the client
```

Both run inside the same container, so `quack:localhost` is reachable from the
client. Quack is installed at lesson time with
`INSTALL quack FROM core_nightly;`.

## Lesson 9 (Postgres) note

The lessons attach Postgres by service name on the compose network:

```sql
ATTACH 'host=postgres user=postgres password=postgres dbname=tws' AS pg (TYPE postgres);
```

## Tear-down

```bash
./scripts/teardown.sh
```

Stops the containers, removes volumes (including MinIO and Postgres data), and
clears generated files under `./data` and `./out`. Re-running `setup.sh`
rebuilds everything. To force a data re-seed without a full teardown, set
`FORCE_REGEN=1` in `.env` and re-run `setup.sh`.

## Notes & caveats

- **Quack is experimental** and ships from `core_nightly`, which moves. If a
  given nightly lacks the `quack` extension, that lesson's hands-on may not run;
  the lesson's teaching still stands. This is the "know the repository and
  stability" point from Lesson 9, live.
- **Iceberg is version-sensitive.** The lab pins pyiceberg 0.7.1 and DuckDB
  1.3.2 (and enables `unsafe_enable_version_guessing` so `iceberg_scan('<dir>')`
  finds the latest metadata); `verify.sh` reports Iceberg status separately. If it shows NOT ready,
  Lessons 1-5 and 7-14 are unaffected.
- **No production data, ever.** Everything is synthetic (`scripts/gen_data.py`,
  seed 42). See `data/README.md` for schemas and provenance.
