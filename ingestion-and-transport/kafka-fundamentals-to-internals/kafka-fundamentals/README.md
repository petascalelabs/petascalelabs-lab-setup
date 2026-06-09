# Kafka Fundamentals — Lab

What this lab gives you:

- A single-broker Kafka 3.7 in KRaft mode (no ZooKeeper) on `kafka:9092`
  inside the compose network, `localhost:29092` from the host
- Confluent Schema Registry on `localhost:8081`
- kafka-ui dashboard on `http://localhost:8082`
- Pre-created topics: `orders`, `theworldshop.clicks`, `theworldshop.payments`
- A sample `clicks.jsonl` mounted at `/data/clicks.jsonl`

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 4 GB free for Docker | 6 GB |
| Disk | 3 GB free | 5 GB |
| CPU | 2 vCPU | 4 vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

This is a *single-broker* lab. It's right for learning the model and the
client APIs; it is **not** a smaller production cluster. Replication-factor
1, no in-sync-replica math, no rebalance under broker loss. Use the
`kafka-internals` lab when you want broker-loss behavior.

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print: `Kafka 3.7 ready, schema registry on :8081, topics 'orders' and 'theworldshop.clicks' created`

## Tear-down

```bash
./scripts/teardown.sh
```

Removes containers and named volumes. The host `data/` directory is untouched.
