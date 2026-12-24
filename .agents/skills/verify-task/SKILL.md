---
name: verify-task
description: >-
  Runs Mihuu's final pre-completion quality audit including dart analyze, flutter test, Clean
  Architecture dependency checks, integer money safety checks, and dead-code inspection. Use
  right before finishing an implementation or bugfix task. Do not use during initial codebase
  exploration or planning phases.
---

# Verify Task

Final audit gate to ensure code changes are clean, architecture-compliant, and verified before reporting completion.

## Checklist & Commands
1. **Codegen freshness (only if `@DriftDatabase`, `@riverpod`, or `@freezed` files changed):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
2. **Static analysis (must be zero errors & zero warnings):**
   ```bash
   dart analyze
   ```
3. **Automated tests (must pass):**
   ```bash
   flutter test
   ```
4. **Clean Architecture boundary audit:**
   - Check `lib/features/*/domain/` for forbidden imports (`package:flutter`, `package:material_ui`, `package:drift`, `package:flutter_riverpod`, `package:go_router`, `package:google_mlkit`, `/data/`, `/presentation/`).
   - Check `lib/features/*/presentation/` for forbidden direct Drift imports (`package:drift`, `app_database`) or raw SQL.
5. **Money safety audit:**
   - Scan changed Dart files for `double` or `num` used in fields/variables named `amount`, `price`, `total`, `subtotal`, `discount`, `tax`, `balance`, `income`, `expense`, or `rupiah`. All currency values must be `int`.
6. **UI minimalism audit:**
   - Confirm new/modified presentation files use custom Mihuu primitives (`lib/core/widgets/mihuu_ui.dart`) instead of raw base Material chrome (`AppBar`, `NavigationBar`, `FloatingActionButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `ChoiceChip`, `AlertDialog`, default `SnackBar`, `InkWell` ripple).
7. **Anti-AI-Slop & diff hygiene audit:**
   - Inspect `git status` and `git diff --stat` to confirm only task-relevant files were touched.
   - Scan modified files for leftover `TODO`, `FIXME`, `print(`, empty `catch` blocks, or unused code/imports.
8. **Report concisely:** Summarize pass/fail status for each gate and list any residual risk or untested edge case.
