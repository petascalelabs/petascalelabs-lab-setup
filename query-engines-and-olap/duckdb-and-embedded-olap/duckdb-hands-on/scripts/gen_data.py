#!/usr/bin/env python3
"""Seed the DuckDB Hands-On lab. Idempotent: skips if data/.generated exists.

Produces, all synthetic TheWorldShop data:
  data/products.parquet                 product_id, category, product_name
  data/customers.parquet (+ in Postgres) customer_id, region, signup_date
  data/orders.parquet                   the fact table (~500k rows)
  data/refunds.parquet, data/refunds.csv subset of refunded orders
  data/fx_rates.parquet                 currency, ts, rate (for ASOF demos)
  data/warehouse/orders                 an Iceberg table, region-partitioned, 2 snapshots
  s3://tws/orders/<YYYY-MM>/part.parquet  same orders, in MinIO (Lessons 05/12/14)
  s3://tws/refunds/<YYYY-MM>/part.parquet
  s3://tws/products/part.parquet
  Postgres tws.customers                 for the Lesson 09 federation join

Re-run with FORCE_REGEN=1 to rebuild everything.
"""
import os
import sys
import time
import datetime as dt

import numpy as np
import pyarrow as pa
import pyarrow.parquet as pq

DATA = os.path.join(os.path.dirname(__file__), "..", "data")
DATA = os.path.abspath(DATA)
SENTINEL = os.path.join(DATA, ".generated")

RNG = np.random.default_rng(42)  # deterministic

REGIONS = ["NA", "EU", "APAC", "LATAM"]
REGION_COUNTRY = {"NA": ["US", "CA"], "EU": ["DE", "FR", "GB"],
                  "APAC": ["IN", "JP", "AU"], "LATAM": ["BR", "MX"]}
REGION_CCY = {"NA": "USD", "EU": "EUR", "APAC": "USD", "LATAM": "USD"}
CATEGORIES = ["Electronics", "Home", "Apparel", "Grocery", "Toys", "Books"]
STATUSES = ["completed", "pending", "cancelled", "refunded"]
STATUS_P = [0.70, 0.12, 0.10, 0.08]

N_PRODUCTS = 200
N_CUSTOMERS = 2000
N_ORDERS = 500_000
MONTHS = ["2026-01", "2026-02", "2026-03", "2026-04", "2026-05", "2026-06"]


def log(msg):
    print(f"[gen_data] {msg}", flush=True)


def build_tables():
    # products
    pid = np.arange(1, N_PRODUCTS + 1)
    products = pa.table({
        "product_id": pid,
        "category": pa.array(RNG.choice(CATEGORIES, N_PRODUCTS)),
        "product_name": pa.array([f"SKU-{i:04d}" for i in pid]),
    })

    # customers
    cid = np.arange(1, N_CUSTOMERS + 1)
    cust_region = RNG.choice(REGIONS, N_CUSTOMERS)
    signup = (np.datetime64("2024-01-01")
              + RNG.integers(0, 700, N_CUSTOMERS).astype("timedelta64[D]"))
    customers = pa.table({
        "customer_id": cid,
        "region": pa.array(cust_region),
        "signup_date": pa.array(signup.astype("datetime64[s]")),
    })

    # orders
    n = N_ORDERS
    order_id = np.arange(1, n + 1)
    customer_id = RNG.integers(1, N_CUSTOMERS + 1, n)
    product_id = RNG.integers(1, N_PRODUCTS + 1, n)
    region = RNG.choice(REGIONS, n)
    country = np.array([RNG.choice(REGION_COUNTRY[r]) for r in REGIONS])  # placeholder
    # vectorized country pick per region
    country = np.empty(n, dtype=object)
    for r in REGIONS:
        mask = region == r
        country[mask] = RNG.choice(REGION_COUNTRY[r], mask.sum())
    currency = np.array([REGION_CCY[r] for r in region], dtype=object)
    status = RNG.choice(STATUSES, n, p=STATUS_P)
    # timestamps across Jan-Jun 2026
    start = np.datetime64("2026-01-01T00:00:00")
    secs = RNG.integers(0, int((np.datetime64("2026-07-01") - start) / np.timedelta64(1, "s")), n)
    order_ts = (start + secs.astype("timedelta64[s]"))
    order_date = order_ts.astype("datetime64[D]")
    month = np.array([str(d)[:7] for d in order_date], dtype=object)
    amount = np.round(RNG.lognormal(mean=3.2, sigma=0.8, size=n), 2)
    internal_notes = np.where(RNG.random(n) < 0.05, "FLAGGED-review", "")

    orders = pa.table({
        "order_id": order_id,
        "customer_id": customer_id,
        "product_id": product_id,
        "country": pa.array(country),
        "region": pa.array(region),
        "status": pa.array(status),
        "currency": pa.array(currency),
        "order_ts": pa.array(order_ts.astype("datetime64[s]")),
        "order_date": pa.array(order_date),
        "month": pa.array(month),
        "amount": amount,
        "internal_notes": pa.array(internal_notes),
    })

    # refunds: subset of refunded orders
    ref_mask = status == "refunded"
    ref_idx = np.nonzero(ref_mask)[0]
    refunds = pa.table({
        "order_id": order_id[ref_idx],
        "refund": np.round(amount[ref_idx] * RNG.uniform(0.3, 1.0, ref_idx.size), 2),
        "region": pa.array(region[ref_idx]),
        "month": pa.array(month[ref_idx]),
    })

    # fx_rates: daily rate per currency (for ASOF demos)
    days = np.arange(np.datetime64("2026-01-01"), np.datetime64("2026-07-01"))
    ccys = ["USD", "EUR"]
    fx_ts, fx_ccy, fx_rate = [], [], []
    for c in ccys:
        base = 1.0 if c == "USD" else 1.08
        for d in days:
            fx_ts.append(np.datetime64(d, "s"))
            fx_ccy.append(c)
            fx_rate.append(round(base * (1 + RNG.normal(0, 0.01)), 4))
    fx = pa.table({"currency": pa.array(fx_ccy), "ts": pa.array(fx_ts),
                   "rate": pa.array(fx_rate)})

    return products, customers, orders, refunds, fx


def write_local(products, customers, orders, refunds, fx):
    os.makedirs(DATA, exist_ok=True)
    pq.write_table(products, os.path.join(DATA, "products.parquet"))
    pq.write_table(customers, os.path.join(DATA, "customers.parquet"))
    pq.write_table(orders, os.path.join(DATA, "orders.parquet"))
    pq.write_table(refunds, os.path.join(DATA, "refunds.parquet"))
    pq.write_table(fx, os.path.join(DATA, "fx_rates.parquet"))
    # refunds also as CSV for the Parquet-vs-CSV comparison (Lesson 05)
    import pyarrow.csv as pacsv
    pacsv.write_csv(refunds, os.path.join(DATA, "refunds.csv"))
    log("wrote local parquet + csv")


def write_minio(orders, refunds, products):
    """Write the same data to MinIO (s3://tws/...) via DuckDB httpfs."""
    import duckdb
    con = duckdb.connect()
    con.execute("INSTALL httpfs; LOAD httpfs;")
    con.execute("""
        CREATE OR REPLACE SECRET minio (TYPE s3, KEY_ID 'minioadmin',
          SECRET 'minioadmin', ENDPOINT 'minio:9000', URL_STYLE 'path',
          USE_SSL false, REGION 'us-east-1');
    """)
    con.register("orders", orders)
    con.register("refunds", refunds)
    con.register("products", products)
    # partition-free, one file per month so globs like s3://tws/orders/2026-03/*.parquet work
    for m in MONTHS:
        con.execute(
            "COPY (SELECT * FROM orders WHERE month = ?) "
            "TO 's3://tws/orders/" + m + "/part.parquet' (FORMAT parquet)", [m])
        con.execute(
            "COPY (SELECT * FROM refunds WHERE month = ?) "
            "TO 's3://tws/refunds/" + m + "/part.parquet' (FORMAT parquet)", [m])
    con.execute("COPY products TO 's3://tws/products/part.parquet' (FORMAT parquet)")
    con.close()
    log("wrote s3://tws/{orders,refunds,products} to MinIO")


def write_postgres(customers):
    """Seed Postgres tws.customers via DuckDB's postgres extension."""
    import duckdb
    con = duckdb.connect()
    con.execute("INSTALL postgres; LOAD postgres;")
    con.execute("ATTACH 'host=postgres port=5432 user=postgres password=postgres dbname=tws' AS pg (TYPE postgres);")
    con.register("customers", customers)
    con.execute("DROP TABLE IF EXISTS pg.public.customers;")
    con.execute("CREATE TABLE pg.public.customers AS SELECT * FROM customers;")
    con.close()
    log("seeded Postgres tws.public.customers")


def write_iceberg(orders):
    """Create an Iceberg table at data/warehouse/orders with two snapshots."""
    from pyiceberg.catalog.sql import SqlCatalog
    wh = os.path.join(DATA, "warehouse")
    os.makedirs(wh, exist_ok=True)
    catalog = SqlCatalog(
        "lab",
        **{"uri": f"sqlite:///{wh}/catalog.db", "warehouse": f"file://{wh}"},
    )
    try:
        catalog.create_namespace("tws")
    except Exception:
        pass
    # small, region-partitioned table; keep a few columns
    cols = ["order_id", "customer_id", "product_id", "region", "amount", "order_date"]
    tbl_arrow = orders.select(cols)
    # cast order_date to a pyiceberg-friendly type
    from pyiceberg.schema import Schema
    import pyarrow as pa
    loc = f"file://{wh}/orders"
    try:
        catalog.drop_table("tws.orders")
    except Exception:
        pass
    table = catalog.create_table("tws.orders", schema=tbl_arrow.schema, location=loc)
    # two appends -> two snapshots (time travel demo)
    half = tbl_arrow.num_rows // 2
    table.append(tbl_arrow.slice(0, half))
    table.append(tbl_arrow.slice(half))
    log("created Iceberg table data/warehouse/orders (2 snapshots)")


def retry(fn, *args, tries=20, delay=2, what=""):
    for i in range(tries):
        try:
            return fn(*args)
        except Exception as e:  # noqa
            log(f"{what} not ready ({i+1}/{tries}): {e}")
            time.sleep(delay)
    raise RuntimeError(f"{what} failed after {tries} tries")


def main():
    force = os.environ.get("FORCE_REGEN", "0") == "1"
    if os.path.exists(SENTINEL) and not force:
        log("data already generated (FORCE_REGEN=1 to rebuild). Skipping.")
        return 0

    log("building synthetic tables...")
    products, customers, orders, refunds, fx = build_tables()
    write_local(products, customers, orders, refunds, fx)

    # External stores: retry, they may still be coming up.
    retry(write_minio, orders, refunds, products, what="MinIO")
    retry(write_postgres, customers, what="Postgres")

    # Iceberg is version-sensitive; don't fail the whole lab if it hiccups.
    try:
        write_iceberg(orders)
    except Exception as e:  # noqa
        log(f"WARNING: Iceberg table generation failed: {e}")
        log("Lessons 1-5 and 7-14 still work; Lesson 6 needs this. See README.")

    with open(SENTINEL, "w") as f:
        f.write(dt.datetime.utcnow().isoformat() + "Z\n")
    log("done.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
