# Datasets - Dimensional Modeling Fundamentals

All datasets are **synthetic** and generated deterministically by
`../_gen_seed.py` (fixed RNG seed). No production data, no PII. Emails use the
reserved `*.example` domains. Freely redistributable under this repo's license.

| File | Contents |
|---|---|
| `raw_customers.csv` | 500 customers: id, name, email, region, country, segment, signup_date |
| `raw_products.csv` | 120 products: id, name, category, brand, list_price, sku |
| `raw_dates.csv` | Date dimension 2025-01-01 .. 2026-06-30 |
| `raw_orders.csv` | 4200 order line items: order_id, customer_id, product_id, order_date, quantity, unit_price, status |

To regenerate: `python3 ../_gen_seed.py` from the stratum root.
