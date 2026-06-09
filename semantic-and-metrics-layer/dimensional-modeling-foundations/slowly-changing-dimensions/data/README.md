# Datasets - Slowly Changing Dimensions

All datasets are **synthetic** and generated deterministically by
`../_gen_seed.py` (fixed RNG seed). No production data, no PII. Emails use the
reserved `*.example` domains. Freely redistributable under this repo's license.

| File | Contents |
|---|---|
| `raw_customers.csv` | 500 customers (base snapshot) |
| `raw_products.csv` | 120 products |
| `raw_dates.csv` | Date dimension 2025-01-01 .. 2026-06-30 |
| `raw_orders.csv` | 4200 order line items |
| `customer_changes.csv` | 335 change events: customer_id, changed_at, column_name, old_value, new_value |

To regenerate: `python3 ../_gen_seed.py` from the stratum root.
