# Kafka Internals & Protocol Deep Dive — Lab

What this lab gives you:

- A **3-broker** Kafka 3.7 cluster in KRaft mode (controller quorum runs on
  the same three brokers, the production topology pattern). Brokers are
  `kafka-1`, `kafka-2`, `kafka-3` on the compose network.
- JMX Prometheus exporters per broker on `localhost:7071`, `:7072`, `:7073`
  for the metrics-driven incident-diagnosis lesson
- kafka-ui dashboard on `http://localhost:8082`
- Helper scripts under `scripts/break/` to inject controlled failure
  (kill a broker, restart it, partition the network between two brokers)
  for the replication, ISR-shrink, and rebalance-storm lessons

## Prerequisites

| | Minimum | Recommended |
|---|---|---|
| RAM | 8 GB free for Docker | 12 GB |
| Disk | 8 GB free | 12 GB |
| CPU | 4 vCPU | 6+ vCPU |
| Docker | 24.x | 24.x or newer |
| OS | macOS 12+, Ubuntu 22.04+, Windows 11 + WSL2 | same |

This lab is intentionally heavier than `kafka-fundamentals/`. Three brokers
plus JMX exporters consume noticeably more memory. If Docker is below 8 GB,
expect broker eviction during compaction or replication-heavy lessons.

## Bring-up

```bash
cp .env.example .env
./scripts/setup.sh
./scripts/verify.sh
```

`verify.sh` should print: `Kafka 3.7 ready (3 brokers, KRaft controller), JMX exporters on :7071-7073, kafka-ui on :8082`

## Failure injection (for the replication / rebalance lessons)

```bash
./scripts/break/kill-broker.sh 2       # kill broker 2
./scripts/break/start-broker.sh 2      # bring it back
./scripts/break/partition.sh 1 2       # block network between broker 1 and 2
./scripts/break/heal.sh                # remove all injected partitions
```

These are **only** for lessons that explicitly ask for them. The default
cluster is healthy.

## Tear-down

```bash
./scripts/teardown.sh
```
