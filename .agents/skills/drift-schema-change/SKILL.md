---
name: drift-schema-change
description: >-
  Safely adds or modifies Drift SQLite tables, increments schemaVersion, implements onUpgrade
  migrations, runs build_runner codegen, and writes in-memory database unit tests. Use when
  creating or altering Drift schema definitions in Mihuu. Do not use for routine read-only
  queries or UI state updates that do not change the database schema.
---

# Drift Schema Change

Executes a safe, verified Drift database schema update with zero silent data loss and deterministic money integrity.

## Procedure
1. **Inspect existing database setup:** Locate the `@DriftDatabase` class and affected table files (avoid reading generated `*.g.dart` unless fixing a codegen error).
2. **Update table definition(s):**
   - Use `IntColumn` for all Rupiah monetary fields (never `RealColumn`).
   - Use UTC `DateTimeColumn` (or explicit ISO-8601 UTC text) for timestamps.
   - Declare primary keys, foreign key references, nullability, defaults, and indexes explicitly.
   - Register any new tables/DAOs in `@DriftDatabase(tables: [...], daos: [...])`.
3. **Bump `schemaVersion` & implement migration:**
   - Increment `schemaVersion` by 1.
   - Add explicit `if (from < N)` migration steps in `MigrationStrategy.onUpgrade` (e.g., `m.createTable(...)`, `m.addColumn(...)`, `m.createIndex(...)`).
   - Ensure `beforeOpen` enables `PRAGMA foreign_keys = ON`.
   - Never drop/recreate user tables destructively.
4. **Run code generation:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. **Write in-memory database unit tests:**
   - Create or update tests under `test/` using `NativeDatabase.memory()` from `package:drift/native.dart` and `flutter_test`.
   - Verify: table creation, CRUD round-trip, integer Rupiah precision, foreign-key enforcement, and `onUpgrade` migration behavior where applicable.
   - Close the in-memory database in `tearDown(() async => db.close())`.
6. **Verify:**
   ```bash
   dart analyze
   flutter test
   ```
   Confirm zero analyzer issues and all tests pass.
