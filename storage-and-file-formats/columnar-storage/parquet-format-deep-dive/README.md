# Parquet, Part 1: Layout, Types, and Encodings — Lab

What this lab gives you:

- A long-running `lab` container (Python 3.12) with PyArrow, DuckDB, NumPy, and
  pandas preinstalled. You run lesson scripts inside it.
- `./work` mounted at `/work` for the Python you write, and `./data` mounted at
  `/data` for the Parquet files you generate.

You inspect a file's on-disk layout two ways: PyArrow's metadata API, and
DuckDB's `parquet_metadata()` / `parquet_schema()` table functions. No separate
CLI tool is needed.

This lab generates all its data synthetically inside the lessons (PyArrow
`pa.array(...)` literals and NumPy). There is no dataset to download.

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
`Parquet lab ready: PyArrow 17.x + DuckDB 1.x, scratch at /work and /data`

## Running lesson scripts

```bash
# write the Python from the lesson into ./work, then:
docker compose exec lab python /work/<script>.py
```

## Tear-down

```bash
./scripts/teardown.sh
```

Stops the containers, removes volumes, and clears generated files under
`./data` and `./work`.
