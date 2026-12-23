---
trigger: model_decision
description: Read when building or styling Flutter screens, widgets, themes, typography, or Indonesian UI microcopy in Mihuu.
---

# Flutter UI & Mihuu Design Rules

## Pastel Visual Identity & Theme Tokens
- Mihuu uses a calm, pastel visual aesthetic (soft neutral surfaces, pastel accent tones for income/expense/categories, generous whitespace, rounded corners).
- Import UI primitives consistently with the project setup (`package:material_ui/material_ui.dart` / Flutter SDK).
- Never hardcode raw hex `Color(...)`, magic spacing numbers, or ad-hoc `TextStyle` definitions inside feature widgets. Define and consume design tokens from `lib/core/theme/` (`ThemeData`, `ColorScheme`, `TextTheme`, and `ThemeExtension` for semantic pastel colors such as income/expense surfaces).
- Maintain readable contrast (WCAG AA) for text and currency figures on pastel backgrounds.

## Widget Composition & Performance
- Use `const` constructors and `const` widget instances wherever possible to minimize unnecessary rebuilds.
- Decompose UI into small, focused `StatelessWidget` or `ConsumerWidget` classes. **Never** create long private `_buildSection()` helper methods returning large widget trees.
- Keep `build()` methods declarative and shallow: no business logic, no formatting calculations mixed with state mutation, and no side effects inside `build()`.
- Scope `ref.watch(...)` with `.select(...)` when a widget only depends on one field of a larger state object.

## 100% Offline Fonts & Assets
- Never fetch fonts over the network at runtime (no `google_fonts` runtime download).
- Bundle custom font files locally under `assets/fonts/` and declare them explicitly in `pubspec.yaml` under `flutter.fonts`. Reference only registered local font families in `lib/core/theme/`.

## Indonesian Microcopy & Formatting
- Write all user-facing text in concise, warm, natural **Bahasa Indonesia** (e.g., *"Catat transaksi"*, *"Belum ada catatan bulan ini"*, *"Total belum cocok, periksa dulu ya"*).
- Format all Rupiah figures via a shared formatter (`Rp25.000`, `-Rp15.000`, `+Rp500.000`) using `intl` with `id_ID` locale and `decimalDigits: 0`.
- Provide clear empty, loading, and recoverable error states on every screen—never leave blank screens or raw Dart exception strings in the UI.
