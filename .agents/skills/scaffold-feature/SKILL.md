---
name: scaffold-feature
description: >-
  Scaffolds a complete Clean Architecture feature folder structure under lib/features/<feature_name>
  with domain, data, and presentation layers and zero dummy or placeholder code. Use when creating a
  brand-new feature module in Mihuu. Do not use for small bugfixes, refactors inside existing
  features, or single-widget UI edits.
---

# Scaffold Feature

Creates a clean, standards-compliant feature module under `lib/features/<feature_name>/` following Mihuu's Feature-First Clean Architecture.

## Inputs
- `feature_name`: `snake_case` identifier (e.g., `budgets`, `savings`, `export`).
- Optional initial domain contract (entity/repository name) **only if explicitly requested** by the user.

## Procedure
1. **Check existing features:** Verify `lib/features/<feature_name>` does not already exist so existing code is never overwritten.
2. **Create standard layer directories:**
   ```text
   lib/features/<feature_name>/
   ├── domain/
   │   ├── entities/
   │   ├── repositories/
   │   └── usecases/
   ├── data/
   │   ├── datasources/
   │   └── repositories/
   └── presentation/
       ├── providers/
       ├── screens/
       └── widgets/
   ```
3. **Avoid dummy code:**
   - If the user only asked to scaffold the folder structure, place `.gitkeep` in empty leaf directories and stop—do **not** create fictitious entities, placeholder screens, or unused repository stubs.
   - If the user specified concrete initial classes, create only those minimal, compiling files while obeying `.agents/rules/clean-architecture.md` (pure Dart in `domain/`, `int` for money, no `TODO` stubs).
4. **Mirror test directory (only when code is generated):** Create `test/features/<feature_name>/` matching the layers that have real code to test.
5. **Verify:**
   - Run `dart analyze` and confirm zero errors or warnings.
   - Confirm `domain/` contains zero Flutter, `material_ui`, Drift, Riverpod, or ML Kit imports.
