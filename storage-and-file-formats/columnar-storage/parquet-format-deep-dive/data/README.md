# Datasets — Parquet, Part 1

This lab ships no static datasets. Every lesson generates its own data at
runtime with PyArrow and NumPy literals (synthetic TheWorldShop orders,
encodings benchmark inputs, nested events). Generated `.parquet` files land in
this directory when you run a lesson script and are cleared by
`scripts/teardown.sh`.

If a future lesson needs a fixed seed file, add it here with its provenance and
license. All data in this lab is synthetic; do not commit production data.
