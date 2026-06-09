# Datasets - Data Vault 2.0

All datasets are **synthetic** and generated deterministically by
`../_gen_seed.py` (fixed RNG seed). No production data, no PII. Emails use the
reserved `*.example` domains. Freely redistributable under this repo's license.

| File | Contents |
|---|---|
| `raw_customers.csv` | 500 customers (order system) |
| `raw_orders.csv` | 4200 order line items |
| `raw_change_log.csv` | 335 attribute change events |
| `raw_crm_contacts.csv` | 620 CRM contacts, ~80% email overlap with customers (intentional identity mismatch) |
| `raw_crm_accounts.csv` | 410 B2B CRM accounts |

To regenerate: `python3 ../_gen_seed.py` from the stratum root.
