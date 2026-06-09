FROM python:3.12-slim

# Pinned so every learner gets the same encodings, stats, and APIs.
RUN pip install --no-cache-dir \
      pyarrow==17.0.0 \
      duckdb==1.1.0 \
      numpy==2.1.1 \
      pandas==2.2.2

WORKDIR /work
# Keep the container alive so lessons can `docker compose exec lab python ...`
CMD ["sleep", "infinity"]
