---
trigger: model_decision
description: Read when designing, creating, or reviewing Dart code across domain, data, or presentation layers in Mihuu.
---

# Clean Architecture Rules (Feature-First)

## Layer Boundaries & Import Restrictions
- **`domain/` (100% Pure Dart):**
  - Contains `entities/`, `repositories/` (abstract contracts), and `usecases/`.
  - **Forbidden imports:** `package:flutter/*`, `package:material_ui/*`, `package:drift/*`, `package:flutter_riverpod/*`, `package:go_router/*`, `package:google_mlkit_*`, `package:cunning_document_scanner/*`, or any file under `data/` or `presentation/`.
  - Entities are immutable (`freezed_annotation` or plain `const` Dart classes with value equality).
  - Error handling uses pure Dart `sealed class` failures/results in `lib/core/error/` or typed domain exceptions—never external functional packages not in `pubspec.yaml`.
  - Keep use cases focused on a single cohesive business action with a clear `call(...)` method; avoid pass-through boilerplate when no domain rule or orchestration exists.

- **`data/` (Infrastructure & Persistence):**
  - Contains `datasources/` (Drift DAOs/queries, local preferences, ML Kit/scanner adapters) and `repositories/` (concrete implementations of `domain/repositories/`).
  - Map Drift row classes / DTOs explicitly to domain entities via dedicated mapper extensions or functions inside `data/`. Never leak Drift `DataClass`, `Companion`, or ML Kit `RecognizedText` into `domain/` or `presentation/`.
  - Catch low-level exceptions (SQLite, platform channel, file I/O) at the repository boundary and convert them to typed domain failures; never swallow errors with empty `catch`.

- **`presentation/` (State & UI):**
  - Contains `providers/` (Riverpod `@riverpod` notifiers/providers), `screens/`, and `widgets/`.
  - Use `riverpod_annotation` (`@riverpod`) with `riverpod_generator` for state controllers (`Notifier` / `AsyncNotifier`).
  - Widgets remain thin: read state via `ref.watch`, dispatch user intents via `ref.read(...notifier)`, and render UI. Never instantiate Drift databases, execute SQL/queries, or embed financial calculation formulas inside widgets.
  - Dependency wiring (binding `data` implementations to `domain` interfaces) happens exclusively in Riverpod providers.

## Cross-Feature Communication
- Features must not import another feature's `data/` or `presentation/` internals.
- Share cross-cutting contracts through `lib/core/` or read another feature only through its public `domain/` interface or exposed Riverpod provider.
