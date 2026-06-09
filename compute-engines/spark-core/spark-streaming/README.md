# Spark Streaming — Lab

What this lab gives you:

- Spark 3.5 in a single container
- A single-broker Kafka (KRaft mode, no ZooKeeper) on `kafka:9092` inside
  the compose network, `localhost:9092` from the host
- A netcat helper container exposing `:9999` for the early DStream lessons
- A sample `orders.jsonl` mounted at `/data/orders.jsonl`
- Spark UI on `http://localhost:4040`

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 6 GB free for Docker | 8 GB |
| Disk | 5 GB free | 8 GB |
| CPU | 4 vCPU | 4+ vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

Kafka is the memory-heaviest piece. If Docker is configured below 6 GB the
broker will OOM-crash silently — increase the Docker Desktop memory slider
before running setup.

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print: `Spark 3.5 ready, Kafka broker reachable on kafka:9092, netcat helper on :9999`

## Tear-down

```bash
./scripts/teardown.sh
```
