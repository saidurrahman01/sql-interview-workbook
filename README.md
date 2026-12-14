# SQL Interview Practice Workbook — free practice dataset

Companion repository for the book *SQL Interview Practice Workbook* by Saidur Rahman (Rowline Studio).
Found a mistake? Please open an issue in this repository.

## Harbor Lane Goods — practice dataset

Fictional online store used by the SQL Interview Practice Workbook
(Rowline Studio, by Saidur Rahman). All names, emails and numbers are
made up. Any match with a real person or business is a coincidence.

## What's in this repository

- `setup_postgresql.sql` — creates the 5 tables and loads all the data
  (PostgreSQL 12 or newer, including 17). Run it once in an EMPTY database.
- `setup_sqlite.sql` — same data for SQLite / DB Browser for SQLite.
- `customers.csv`, `products.csv`, `employees.csv`, `orders.csv`,
  `order_items.csv` — the same data as plain CSV files.
- `solutions_postgresql.sql` — all 50 workbook solutions with their
  expected outputs, so you can run and check every answer yourself.
- `VALIDATION_REPORT.md` — how the solutions and expected outputs were
  verified against this dataset (14 Dec 2026).

## Size

- customers: 904 rows · products: 30 rows · employees: 15 rows
- orders: 2,989 rows · order_items: 5,421 rows
- Orders run from 2025-01-01 to 2026-06-30.

## Quick start (PostgreSQL)

1. Install PostgreSQL (free, postgresql.org/download).
2. Create an empty database, e.g. `harbor`.
3. In pgAdmin open the Query Tool and run `setup_postgresql.sql`,
   or in a terminal: `psql -d harbor -f setup_postgresql.sql`
4. Check: `SELECT COUNT(*) FROM orders;` should return 2989.

## Quick start (SQLite)

Create a new database in DB Browser for SQLite and run
`setup_sqlite.sql`. Note: 33 of the 50 workbook solutions run
unchanged in SQLite with the same results. Two more (Problems 19
and 39) run but need `julianday()` for date differences in SQLite,
because subtracting date text gives wrong answers there. The rest
use PostgreSQL-only syntax (ILIKE, DATE literals, :: casts,
DATE_TRUNC, PERCENTILE_CONT, generate_series, DISTINCT ON), so
PostgreSQL is recommended for the full workbook.

## Revenue rule used in the workbook

line revenue = quantity * unit_price * (1 - discount_pct / 100.0)
net sales = sum of line revenue for orders with status = 'Delivered'

Use order_items.unit_price (the price at the time of the order),
not products.unit_price.

## Licence

Licensed for your personal learning (or one classroom/teaching use
you run yourself). Please do not resell, re-upload or share the
files. You may publish your own solutions and short excerpts with
credit.
