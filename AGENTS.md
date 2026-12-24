# Mihuu — AI Agent Project Instructions

## 1. Project Context
- **App:** Mihuu — 100% offline personal income/expense tracker with offline receipt scanning.
- **Zero Network Dependency:** All persistence, OCR, formatting, and assets (including fonts) must work fully offline.
- **Language Split:** UI copy, labels, validation messages, and user-facing strings use **Bahasa Indonesia** (concise & warm). All code, identifiers, file names, comments, and commits use **English**.

## 2. Actual Tech Stack (`pubspec.yaml`)
- **SDK & Lint:** Dart `^3.14.3`, Flutter SDK, `flutter_lints ^6.0.0`.
- **UI & Navigation:** `material_ui ^1.1.0` (low-level host only — **never** use base Material chrome; use custom minimalist primitives in `lib/core/widgets/mihuu_ui.dart`), `cupertino_icons ^1.0.8`, `go_router ^18.2.1`, `intl ^0.20.3`.
- **State & Models:** `flutter_riverpod ^3.5.0`, `riverpod_annotation ^4.0.8`, `riverpod_generator ^4.0.10`, `freezed_annotation ^3.1.0`, `freezed ^4.0.3`.
- **Local Persistence:** `drift ^2.36.0`, `drift_flutter ^0.3.1`, `drift_dev ^2.36.0`, `path_provider ^2.1.7`, `shared_preferences ^2.5.6`.
- **Offline OCR:** `google_mlkit_text_recognition ^1.0.3`, `cunning_document_scanner ^3.1.0`.
- **Codegen & Tooling:** `build_runner ^2.17.2`, `flutter_test` (SDK).
- Do **not** assume or import uninstalled packages (e.g., `fpdart`, `mocktail`, `google_fonts`). Check `pubspec.yaml` first.

## 3. Clean Architecture Map (Feature-First)
```text
lib/
├── core/                         # Shared infrastructure: constants, database, error, router, theme, utils, widgets
└── features/<feature>/           # dashboard, transactions, categories, receipt_scanner
    ├── domain/                   # 100% pure Dart: entities/, repositories/ (abstract), usecases/
    ├── data/                     # datasources/ (Drift/ML Kit), repositories/ (implementations & mappers)
    └── presentation/             # providers/ (@riverpod), screens/, widgets/
```
- **Dependency Direction:** `presentation` -> `domain` <- `data`. Never import `data` or `presentation` inside `domain`.
- **Money Rule:** Always represent Indonesian Rupiah (IDR) as `int` (whole Rupiah). Never use `double` or `num` for currency.

## 4. Anti-AI-Slop Principles (Mandatory)
- **Strict Clean Architecture:** Keep `domain/` 100% pure Dart (no `flutter`, `material_ui`, `drift`, `flutter_riverpod`, `go_router`, or ML Kit imports). Widgets must never access Drift tables/DAOs or run business calculations directly.
- **No Slop & YAGNI:** Do not invent unused abstractions, wrapper layers, or speculative features. Do not write comments that merely restate obvious code (comment only to explain non-trivial *why*). Never leave `TODO` placeholders, hidden mock data, or empty `catch` blocks.
- **No Silent Hallucination:** Never fabricate classes, methods, Drift APIs, Riverpod annotations, or packages not present in `pubspec.yaml` or the SDK. When unsure, inspect the source file or installed package first.
- **Small Focused Diffs:** Modify only lines and files strictly required for the task. Do not reformat unrelated files.
- **Mandatory Verification Loop:** A task is never complete until `dart analyze` has zero errors/warnings and relevant `flutter test` suites pass.

## 5. Token Efficiency Rules
- **Targeted Reading:** Never read the entire repository or generated `*.g.dart` / `*.freezed.dart` files unless diagnosing a codegen/build error. Search for specific paths or symbols first.
- **Plan Before Code:** For any task modifying more than 2 files, present a concise plan (max 10 bullet points) before editing.
- **Concise Output:** Respond directly to the point without filler greetings/sign-offs and without pasting back full contents of long files already written to disk.
- **No Unsolicited Refactoring:** Never refactor modules outside the current prompt scope.

## 6. Mandatory Verification Commands
Run after code changes (and before reporting completion):
```bash
dart run build_runner build --delete-conflicting-outputs  # When Drift, Riverpod, or Freezed files change
dart analyze
flutter test
```
