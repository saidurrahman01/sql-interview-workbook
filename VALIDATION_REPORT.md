# SQL Interview Practice Workbook — validation report (14 Dec 2026)

Companion validation report for the book *SQL Interview Practice Workbook*
by Saidur Rahman (Rowline Studio). All 50 solutions are in
`solutions_postgresql.sql` in this repository.

## What was checked

- Dataset row counts re-counted from the published setup script:
  customers 904, products 30, employees 15, orders 2,989,
  order_items 5,421 — all match the book, cover and README.
- All 50 solutions executed against the dataset in SQLite:
  - 35 run unchanged; **33 of those give exactly the printed expected
    output** (row count and first rows; Problem 24 differs only in NULL
    display).
  - Problems 19 and 39 run in SQLite but subtract date text, which gives
    wrong day counts there. The book now says so and gives the
    `julianday()` form. Their printed outputs were re-derived with
    `julianday()` and match.
  - 15 solutions use PostgreSQL-only syntax (6, 10, 14, 16, 20, 32, 33,
    37, 41, 42, 43, 46, 47, 49, 50) and cannot run in SQLite. Their
    expected outputs come from the original PostgreSQL 16.2 run
    (`expected_pg16.json`); the two changed in this pass (16, 37) were
    re-derived independently from the dataset:
    - Problem 16: buyers 2025 = 430, H1 2026 = 403 (unchanged).
    - Problem 37: 1 Mar 2026 moving average = 5.29 (was 7.00 with the
      partial-window bug); full March series recomputed with the
      calendar starting 23 Feb 2026.
- Honest limit: no PostgreSQL server was available in this environment
  on 14 Dec 2026, so the 15 PostgreSQL-only queries were not re-run on
  PostgreSQL itself in this pass. Syntax was reviewed; changed queries
  were re-derived as above.

## Corrections made 14 Dec 2026 (pre-publication review)

1. Problem 19: filter `status IN ('Shipped','Delivered')` — Returned
   orders (133, all with ship dates) were wrongly included. New
   expected output: Germany 3.8 (188), Australia 3.5 (97),
   Bangladesh 3.5 (117), United Arab Emirates 3.5 (219), India 3.3
   (385), United Kingdom 3.3 (375), United States 3.3 (722),
   Canada 3.2 (254), Nigeria 3.1 (153). Total 2,510 orders.
2. Problem 37: calendar now starts 23 Feb 2026 and March rows are
   filtered after the moving average, so 1–6 March are true 7-day
   averages (5.29, 5.14, 4.86, 4.71, 4.43, 4.14).
3. Problem 22: explanation now states the total — 350 of 904 customers
   have never ordered.
4. Problem 45: `MIN(rn) FILTER (WHERE cum_share >= 0.80)` replaces the
   `COUNT(...) + 1` form, so an exact-80% landing is handled. Answer
   unchanged: 16 of 29 products.
5. Problem 40: `NTILE(4) OVER (ORDER BY sales DESC, customer_id)`
   tie-breaker. Quartile summary unchanged.
6. Problems 11 and 36: deterministic tie-breakers added
   (`ORDER BY orders DESC, status`;
   `ORDER BY share_pct DESC, net_sales DESC, category`).
7. Problem 16: explicit date bounds for 2025 and H1 2026.
8. Problem 20: question now says "Delivered orders…".
   Problem 30: question now says "counting orders of any status".
   Problem 42: question now asks for mean, median and P90.
9. Appendix A: script now ends with `COMMIT;` and the header comment
   says it creates the 5 empty tables only.
10. SQLite claim corrected everywhere (book pp.7–8, README): 33 of 50
    run unchanged with the same results; Problems 19/39 need
    `julianday()` in SQLite.
11. Copyright page: ISBN placeholder sentence removed; licence wording
    made identical on the copyright page, the Licence section and the
    README (personal learning or one classroom/teaching use).
12. Back cover: "original interview-style problems" (was "real
    interview problems"); "companion dataset" (was "included dataset").
13. EPUB: contents (nav + NCX) order now matches reading order (all
    problem levels, then all solution levels); duplicate text-only
    cover page removed from the spine.

## Rebuild verification

- Paperback interior: 58 pages, 432 × 648 pt (6 × 9 in), all fonts
  embedded (Noto Sans family + Noto Sans Mono).
- Print cover: 891.404 × 666 pt = 12.381 × 9.25 in
  (6 + 6 + spine 0.131 + 0.25 bleed, white paper, 58 pages), fonts
  embedded, plain white barcode area, "US $14.99" printed.
- Kindle cover: 1600 × 2560 px JPG.
- EPUB: mimetype first/stored, container/OPF parse, manifest and spine
  consistent, 50 problems present exactly twice (problem + solution),
  nav/NCX order = spine order, no cover.xhtml in spine.
- Contents page numbers spot-checked against the PDF: Welcome 7,
  About the dataset 9, Level 1 11, Solutions 19, Interview tips 55,
  Appendix A 57.
- Title/subtitle/author consistent across interior, covers, EPUB
  metadata and upload guide.
