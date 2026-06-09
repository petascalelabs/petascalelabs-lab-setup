# Spark Fundamentals — Lab

What this lab gives you:

- Spark 3.5 running in a single container (driver + local executors)
- A sample `orders.csv` mounted at `/data/orders.csv` inside the container
- An `sbt`-ready Scala project skeleton at `/workspace/`
- Spark UI on `http://localhost:4040`

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 4 GB free for Docker | 8 GB |
| Disk | 3 GB free | 5 GB |
| CPU | 2 vCPU | 4 vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

On Apple Silicon (M1/M2/M3): Docker pulls the `arm64` variant of the Spark
image automatically. No Rosetta needed.

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print: `Spark 3.5 ready, sample orders.csv mounted at /data/orders.csv`

## Tear-down

```bash
./scripts/teardown.sh
```

Removes the container and its named volume. The `data/` directory on disk is
untouched.
