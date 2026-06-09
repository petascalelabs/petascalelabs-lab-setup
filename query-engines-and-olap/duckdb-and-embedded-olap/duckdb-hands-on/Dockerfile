FROM python:3.12-slim

# DuckDB CLI version is pinned so every learner gets the same engine, storage
# format, and EXPLAIN output the lessons reference.
ARG DUCKDB_VERSION=1.3.2

RUN apt-get update \
 && apt-get install -y --no-install-recommends curl unzip ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Install the DuckDB CLI for the host architecture (amd64 / arm64).
RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) cands="amd64";; \
      arm64) cands="aarch64 arm64";; \
      *) echo "unsupported arch: $arch" >&2; exit 1;; \
    esac; \
    ok=0; \
    for c in $cands; do \
      url="https://github.com/duckdb/duckdb/releases/download/v${DUCKDB_VERSION}/duckdb_cli-linux-${c}.zip"; \
      if curl -fsSL -o /tmp/duckdb.zip "$url"; then ok=1; break; fi; \
    done; \
    test "$ok" = 1; \
    unzip -o /tmp/duckdb.zip -d /usr/local/bin; \
    rm /tmp/duckdb.zip; \
    duckdb --version

# Python toolchain. Pinned for reproducibility. pyiceberg writes the Iceberg
# table the lessons read; polars/pandas back the Arrow zero-copy lesson.
RUN pip install --no-cache-dir \
      duckdb==1.3.2 \
      pyarrow==17.0.0 \
      numpy==2.1.1 \
      pandas==2.2.2 \
      polars==1.9.0 \
      "pyiceberg[sql-sqlite]==0.7.1"

# Bake the stable extensions so a learner with no network can still run the
# core lessons. Quack ships from core_nightly and is installed by Lesson 11.
RUN duckdb -c "INSTALL httpfs; INSTALL iceberg; INSTALL postgres;"

COPY .duckdbrc /root/.duckdbrc

WORKDIR /lab
# Keep the container alive so lessons run via: docker compose exec lab duckdb
CMD ["sleep", "infinity"]
