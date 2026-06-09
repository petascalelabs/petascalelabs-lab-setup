# Datasets - Conformed Dimensions & the Bus Matrix

All datasets are **synthetic** and generated deterministically by
`../_gen_seed.py` (fixed RNG seed). No production data, no PII. Emails use the
reserved `*.example` domains. Freely redistributable under this repo's license.

| File | Contents |
|---|---|
| `raw_customers.csv` | 500 customers |
| `raw_products.csv` | 120 products |
| `raw_dates.csv` | Date dimension |
| `raw_orders.csv` | 4200 order line items |
| `customer_changes.csv` | 335 change events |
| `fact_support_ticket.csv` | 1200 tickets, customer keyed by EMAIL, ISO timestamp |
| `fact_web_session.csv` | 8000 sessions, customer keyed by web_user_id, epoch-millis timestamp |

To regenerate: `python3 ../_gen_seed.py` from the stratum root.
