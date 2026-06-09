# Datasets - One Big Table & Wide-Table Design

All datasets are **synthetic** and generated deterministically by
`../_gen_seed.py` (fixed RNG seed). No production data, no PII. Emails use the
reserved `*.example` domains. Freely redistributable under this repo's license.

| File | Contents |
|---|---|
| `raw_customers.csv` | 500 customers |
| `raw_orders.csv` | 4200 order line items |
| `raw_products.csv` | 120 products |

To regenerate: `python3 ../_gen_seed.py` from the stratum root.
