---
trigger: model_decision
description: Read when writing or modifying Drift database tables, migrations, DAOs, financial calculations, or date/time persistence.
---

# Drift Database & Money Safety Rules

## Money Representation (Strict Integer IDR)
- **Always `int`:** Store, pass, and compute all Indonesian Rupiah amounts as `int` (whole Rupiah, e.g., `25000` for Rp25.000).
- **No `double` / `num`:** Never use `double`, `float`, or `num` for amounts, prices, subtotals, discounts, taxes, balances, or summaries.
- **Deterministic Math Validation:**
  - Validate amounts before persistence: reject negative item prices or zero/negative quantities where domain rules forbid them.
  - Compute line totals and aggregates in pure integer Dart arithmetic (`lineTotal = quantity * unitPrice`, `netTotal = subtotal - discount + tax + serviceCharge`).
  - For percentage calculations (e.g., tax or discount rate), perform integer-safe rounding (`(base * percent + 50) ~/ 100` or `.round()`) explicitly in a pure domain helper with unit tests.

## Drift Schema & Migration Safety
- Define tables cleanly in `lib/core/database/` or feature datasources registered in the central `AppDatabase`.
- Enforce database invariants at the schema level:
  - Monetary columns use `IntColumn` (never `RealColumn`).
  - Enable foreign keys in `MigrationStrategy.beforeOpen`: `await customStatement('PRAGMA foreign_keys = ON');`.
  - Add indexes on frequently queried columns (e.g., transaction date, category ID, type).
- **Safe Migrations:**
  - Any schema change (new table, added/renamed/dropped column, constraint/index change) requires incrementing `schemaVersion` and implementing explicit `onUpgrade` steps.
  - Never use destructive `deleteEverything()` migrations in production code paths.
  - Wrap multi-step writes (e.g., inserting a receipt header + line items + transaction) in `database.transaction(() async { ... })`.

## Date & Time Handling
- Persist timestamps in **UTC** (Drift `DateTimeColumn` stored consistently as UTC, or ISO-8601 UTC text when explicit string serialization is required).
- For calendar-day filters (daily/monthly summaries), convert local day boundaries (`DateTime(year, month, day)`) to UTC ranges `[startUtc, endUtc)` before querying.
- Format dates and currency strictly in presentation helpers using `intl` (`DateFormat`, `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0)`).
