# Parquet, Part 2: Indexing, Encryption, and Engines — Lab

What this lab gives you:

- A long-running `lab` container (Python 3.12) with PyArrow (including the
  encryption extra), DuckDB, NumPy, and pandas preinstalled.
- `./work` mounted at `/work` for the Python you write, and `./data` mounted at
  `/data` for the Parquet files you generate.

All data is generated synthetically inside the lessons (predicate-pushdown
benchmark inputs, an encrypted employees table). There is no dataset to
download. The encryption lab uses an in-memory KMS defined in the lesson, so no
real key service is required.

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 2 GB free for Docker | 4 GB |
| Disk | 2 GB free | 4 GB |
| CPU | 2 vCPU | 4 vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print:
`Parquet Part 2 lab ready: PyArrow 17.x + DuckDB 1.x, scratch at /work and /data`

## Running lesson scripts

```bash
# write the Python from the lesson into ./work, then:
docker compose exec lab python /work/<script>.py
```

## Tear-down

```bash
./scripts/teardown.sh
```
