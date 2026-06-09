FROM python:3.12-slim

# pyarrow[encryption] pulls the AES-GCM modular-encryption support used in the
# encryption lab. Pinned for reproducible encodings, stats, and APIs.
RUN pip install --no-cache-dir \
      "pyarrow[encryption]==17.0.0" \
      duckdb==1.1.0 \
      numpy==2.1.1 \
      pandas==2.2.2

WORKDIR /work
CMD ["sleep", "infinity"]
