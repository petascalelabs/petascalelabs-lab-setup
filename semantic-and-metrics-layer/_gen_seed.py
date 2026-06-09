#!/usr/bin/env python3
"""Deterministic synthetic seed generator for the Strata 7 (Semantic & Metrics
Layer) modeling labs. Run once to (re)write the committed CSVs in each course
slice's data/ directory.

Schemas are per-course: the same logical entity (customers, orders, products)
uses different column names in different courses because the lessons do. Vault
uses `name`/`email`; OBT uses `name`/`price`; the Kimball track uses
`customer_name`/`customer_email`/`list_price`. Each slice ships its own CSVs so
these do not collide.

Output is fully deterministic (fixed RNG seed) so the row counts the lesson
verify steps quote stay stable.

Usage:  python3 _gen_seed.py
"""
import csv, os, random
from datetime import date, timedelta

random.seed(7)
HERE = os.path.dirname(os.path.abspath(__file__))
T1 = os.path.join(HERE, "dimensional-modeling-foundations")
T2 = os.path.join(HERE, "modeling-alternatives-vault-obt")

REGIONS = ["NA", "EU", "APAC", "LATAM"]
COUNTRIES = {"NA": ["US", "CA"], "EU": ["UK", "DE", "FR"], "APAC": ["IN", "JP", "AU"], "LATAM": ["BR", "MX"]}
SEGMENTS = ["bronze", "silver", "gold"]
CATEGORIES = ["Electronics", "Home", "Apparel", "Grocery", "Sports", "Books"]
SUBCATS = {"Electronics": ["Phones", "Audio"], "Home": ["Kitchen", "Decor"], "Apparel": ["Tops", "Shoes"],
           "Grocery": ["Snacks", "Beverages"], "Sports": ["Outdoor", "Fitness"], "Books": ["Fiction", "Tech"]}
BRANDS = ["Acme", "Globex", "Initech", "Umbrella", "Soylent", "Hooli"]
FIRST = ["Priya", "Dev", "Mara", "Tom", "Ines", "Wei", "Sara", "Luca", "Noor", "Ravi", "Ana", "Kojo"]
LAST = ["Shah", "Ng", "Diaz", "Park", "Kone", "Silva", "Roy", "Cohen", "Ito", "Abara", "Fox", "Liu"]


def w(path, header, rows):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", newline="") as f:
        wr = csv.writer(f)
        wr.writerow(header)
        wr.writerows(rows)


# ---------- shared base entities (random draws, reused across slices) ----------
base_customers = []  # (id, fname, lname, email, region, country, segment, signup)
for cid in range(1, 501):
    region = random.choice(REGIONS)
    country = random.choice(COUNTRIES[region])
    fname, lname = random.choice(FIRST), random.choice(LAST)
    email = f"user{cid}@theworldshop.example"
    seg = random.choice(SEGMENTS)
    signup = date(2024, 1, 1) + timedelta(days=random.randint(0, 540))
    base_customers.append((cid, fname, lname, email, region, country, seg, signup.isoformat()))

base_products = []  # (id, cat, subcat, brand, price)
for pid in range(1, 121):
    cat = random.choice(CATEGORIES)
    subcat = random.choice(SUBCATS[cat])
    base_products.append((pid, cat, subcat, random.choice(BRANDS), round(random.uniform(5, 500), 2)))

# date dimension 2025-01-01 .. 2026-06-30
date_rows = []
d, end = date(2025, 1, 1), date(2026, 6, 30)
while d <= end:
    q = (d.month - 1) // 3 + 1
    date_rows.append([int(d.strftime("%Y%m%d")), d.isoformat(), d.strftime("%A"), d.month, f"Q{q}", d.year])
    d += timedelta(days=1)
date_keys = [r[0] for r in date_rows]

base_orders = []  # (id, cust, prod, date_key, qty, unit_price, status)
for oid in range(1, 4201):
    prod = random.randint(1, 120)
    base_orders.append((oid, random.randint(1, 500), prod, random.choice(date_keys),
                        random.randint(1, 6), base_products[prod - 1][4],
                        random.choices(["completed", "returned", "cancelled"], weights=[88, 8, 4])[0]))

# customer attribute change log (~335 events)
changes = []
for cid in random.sample(range(1, 501), 110):
    for _ in range(random.randint(1, 5)):
        col = random.choice(["region", "segment", "customer_email", "customer_name"])
        ch = date(2025, 2, 1) + timedelta(days=random.randint(0, 480))
        if col == "region":
            old, new = random.sample(REGIONS, 2)
        elif col == "segment":
            old, new = random.sample(SEGMENTS, 2)
        elif col == "customer_email":
            old, new = f"old{cid}@x.example", f"user{cid}@theworldshop.example"
        else:
            old, new = "Old Name", f"{random.choice(FIRST)} {random.choice(LAST)}"
        changes.append([cid, ch.isoformat(), col, old, new])
changes.sort(key=lambda r: (r[1], r[0]))
CHG_HEADER = ["customer_id", "changed_at", "column_name", "old_value", "new_value"]

# ---------- Track 7.1 (Kimball) projections ----------
K_CUST_H = ["customer_id", "customer_name", "customer_email", "region", "country", "segment", "signup_date"]
k_customers = [[c[0], f"{c[1]} {c[2]}", c[3], c[4], c[5], c[6], c[7]] for c in base_customers]
K_PROD_H = ["product_id", "product_name", "category", "brand", "list_price", "product_sku"]
k_products = [[p[0], f"{p[1]} Item {p[0]}", p[1], p[3], p[4], f"SKU-{1000 + p[0]}"] for p in base_products]
K_ORD_H = ["order_id", "customer_id", "product_id", "order_date", "quantity", "unit_price", "status"]
k_orders = [[o[0], o[1], o[2], o[3], o[4], o[5], o[6]] for o in base_orders]
K_DATE_H = ["date_key", "full_date", "day_of_week", "month", "quarter", "year"]

# conformed facts
support = []  # ticket_id, customer_email, created_at, priority, resolution_minutes
for tid in range(1, 1201):
    c = base_customers[random.randint(0, 499)]
    created = date(2025, 3, 1) + timedelta(days=random.randint(0, 450))
    ts = f"{created.isoformat()}T{random.randint(0,23):02d}:{random.randint(0,59):02d}:00"
    support.append([tid, c[3], ts, random.choice(["low", "medium", "high"]), random.randint(5, 2880)])
SUP_H = ["ticket_id", "customer_email", "created_at", "priority", "resolution_minutes"]

sessions = []  # session_id, web_user_id, timestamp_ms, duration_seconds, page_views
for sid in range(1, 8001):
    if random.random() < 0.6:
        web = f"wu_{random.randint(1,500):06d}"
    else:
        web = f"wu_{random.randint(900000, 999999)}"
    day = date(2025, 1, 1) + timedelta(days=random.randint(0, 540))
    epoch_ms = (day - date(1970, 1, 1)).days * 86400000 + random.randint(0, 86399) * 1000
    sessions.append([sid, web, epoch_ms, random.randint(15, 3600), random.randint(1, 25)])
SESS_H = ["session_id", "web_user_id", "timestamp_ms", "duration_seconds", "page_views"]

# ---------- Track 7.2 Vault projections ----------
V_CUST_H = ["customer_id", "name", "email", "region", "country", "signup_date"]
v_customers = [[c[0], f"{c[1]} {c[2]}", c[3], c[4], c[5], c[7]] for c in base_customers]
V_ORD_H = ["order_id", "customer_id", "product_id", "order_date", "amount", "status"]
v_orders = [[o[0], o[1], o[2], o[3], round(o[4] * o[5], 2), o[6]] for o in base_orders]
# CRM contacts: string contact_id C-####, ~80% email overlap with customers, rest new
V_CONTACT_H = ["contact_id", "full_name", "primary_email", "country"]
v_contacts = []
n = 0
for cid in random.sample(range(1, 501), 480):
    n += 1
    c = base_customers[cid - 1]
    name = f"{c[1]} {c[2]}" if random.random() < 0.85 else f"{c[1]} {c[2][0]}. {c[2]}"
    email = c[3] if random.random() < 0.8 else f"{c[1].lower()}.{c[2].lower()}@corp.example"
    v_contacts.append([f"C-{7000 + n}", name, email, c[5]])
for _ in range(140):
    n += 1
    nid = random.randint(10000, 99999)
    v_contacts.append([f"C-{7000 + n}", f"{random.choice(FIRST)} {random.choice(LAST)}", f"new{nid}@partner.example", random.choice(["US", "UK", "IN"])])
V_ACCT_H = ["crm_account_id", "account_name", "region", "tier"]
v_accounts = [[f"A-{2000 + i}", f"Account {i}", random.choice(REGIONS), random.choice(["SMB", "Mid", "Enterprise"])] for i in range(1, 411)]

# ---------- Track 7.2 OBT projections ----------
O_CUST_H = ["customer_id", "name", "email", "region", "signup_date"]
o_customers = [[c[0], f"{c[1]} {c[2]}", c[3], c[4], c[7]] for c in base_customers]
O_ORD_H = ["order_id", "customer_id", "product_id", "order_date", "amount", "status"]
o_orders = v_orders
O_PROD_H = ["product_id", "name", "category", "price", "product_sku", "product_subcategory"]
o_products = [[p[0], f"{p[1]} Item {p[0]}", p[1], p[4], f"SKU-{1000 + p[0]}", p[2]] for p in base_products]

# ---------- write per-slice ----------
fund = os.path.join(T1, "dimensional-modeling-fundamentals", "data")
scd = os.path.join(T1, "slowly-changing-dimensions", "data")
conf = os.path.join(T1, "conformed-dimensions-bus-matrix", "data")
vault = os.path.join(T2, "data-vault-2", "data")
obt = os.path.join(T2, "one-big-table", "data")
choose = os.path.join(T2, "choosing-modeling-style", "data")


def kimball_base(dd):
    w(os.path.join(dd, "raw_customers.csv"), K_CUST_H, k_customers)
    w(os.path.join(dd, "raw_products.csv"), K_PROD_H, k_products)
    w(os.path.join(dd, "raw_dates.csv"), K_DATE_H, date_rows)
    w(os.path.join(dd, "raw_orders.csv"), K_ORD_H, k_orders)


kimball_base(fund)
kimball_base(scd)
w(os.path.join(scd, "customer_changes.csv"), CHG_HEADER, changes)
kimball_base(conf)
w(os.path.join(conf, "customer_changes.csv"), CHG_HEADER, changes)
w(os.path.join(conf, "fact_support_ticket.csv"), SUP_H, support)
w(os.path.join(conf, "fact_web_session.csv"), SESS_H, sessions)

w(os.path.join(vault, "raw_customers.csv"), V_CUST_H, v_customers)
w(os.path.join(vault, "raw_orders.csv"), V_ORD_H, v_orders)
w(os.path.join(vault, "raw_change_log.csv"), CHG_HEADER, changes)
w(os.path.join(vault, "raw_crm_contacts.csv"), V_CONTACT_H, v_contacts)
w(os.path.join(vault, "raw_crm_accounts.csv"), V_ACCT_H, v_accounts)

w(os.path.join(obt, "raw_customers.csv"), O_CUST_H, o_customers)
w(os.path.join(obt, "raw_orders.csv"), O_ORD_H, o_orders)
w(os.path.join(obt, "raw_products.csv"), O_PROD_H, o_products)

w(os.path.join(choose, "raw_customers.csv"), O_CUST_H, o_customers)
w(os.path.join(choose, "raw_orders.csv"), O_ORD_H, o_orders)
w(os.path.join(choose, "raw_products.csv"), O_PROD_H, o_products)

print("counts:")
for nm, rows in [("customers", k_customers), ("products", k_products), ("dates", date_rows),
                 ("orders", k_orders), ("customer_changes", changes), ("support", support),
                 ("sessions", sessions), ("crm_contacts", v_contacts), ("crm_accounts", v_accounts)]:
    print(f"  {nm}: {len(rows)}")
