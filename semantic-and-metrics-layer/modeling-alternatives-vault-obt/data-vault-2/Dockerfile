FROM debian:bookworm-slim
ARG TARGETARCH=amd64
ARG DUCKDB_VERSION=1.1.3
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl unzip \
 && case "$TARGETARCH" in arm64) dl=aarch64;; *) dl=amd64;; esac \
 && curl -fsSL -o /tmp/duckdb.zip \
      "https://github.com/duckdb/duckdb/releases/download/v${DUCKDB_VERSION}/duckdb_cli-linux-${dl}.zip" \
 && unzip /tmp/duckdb.zip -d /usr/local/bin \
 && rm /tmp/duckdb.zip \
 && apt-get purge -y curl unzip && apt-get autoremove -y && rm -rf /var/lib/apt/lists/*
WORKDIR /work
HEALTHCHECK --interval=10s --timeout=5s --retries=5 CMD duckdb -c "SELECT 1" || exit 1
ENTRYPOINT ["tail", "-f", "/dev/null"]
