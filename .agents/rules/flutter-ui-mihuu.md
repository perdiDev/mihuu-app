---
trigger: model_decision
description: Read when building or styling Flutter screens, widgets, themes, typography, or Indonesian UI microcopy in Mihuu.
---

# Flutter UI & Mihuu Design Rules

## Modern Minimalist Visual Identity (No Base Material UI Chrome)
- Mihuu uses a **modern, minimalist** visual aesthetic: clean neutral surfaces, subtle hairline borders, crisp typography with tight display tracking, generous whitespace, calm color accents, and zero visual clutter.
- **Do NOT render default/base Material UI widgets or chrome** (`AppBar`, `NavigationBar`, `FloatingActionButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `ChoiceChip`, `AlertDialog`, default `SnackBar`, default `InputDecoration` floating labels, `InkWell` ripples, `CircularProgressIndicator`, `LinearProgressIndicator`).
- Build and reuse Mihuu's own minimalist UI primitives from `lib/core/widgets/mihuu_ui.dart` (`MihuuHeader`, `MihuuBottomNav`, `MihuuButton`, `MihuuIconButton`, `MihuuChip`, `MihuuTextField`, `MihuuFab`, `MihuuLoader`, `showMihuuConfirmDialog`, `showMihuuToast`).
- Keep `package:material_ui/material_ui.dart` strictly as a low-level host (app root, `Scaffold`, `Icons`, `ThemeData`, `TextField` engine, `showDatePicker`, `showModalBottomSheet`)—never expose its default styling or ripple splash (`NoSplash.splashFactory`).
- Never hardcode raw hex `Color(...)`, magic spacing numbers, or ad-hoc `TextStyle` definitions inside feature widgets. Define and consume design tokens from `lib/core/theme/` (`MihuuDesignSystem`, `ThemeData`, `ColorScheme`, `TextTheme`).
- Maintain readable contrast (WCAG AA) for text and currency figures on all theme surfaces.
- **No downward arrow/chevron on calendar/period triggers:** Calendar, date, and period selector pills or buttons must **never** include a downward arrow/chevron icon (`chevronDown`, `arrow_drop_down`, `keyboard_arrow_down`, etc.).
- **Clean currency inputs (no nested box & always-visible `Rp`):**
  - When wrapping a `TextField` inside a custom decorated `Container`, ALWAYS set `filled: false` (along with `border: InputBorder.none`, `enabledBorder: InputBorder.none`, `focusedBorder: InputBorder.none`) so the global `InputDecorationTheme` does not render a second filled rectangle inside the outer border.
  - For Rupiah input fields, do NOT put `(Rp)` in the field label. Instead, render `Rp ` inside the input container as a static `Text('Rp ')` widget in a `Row` next to `Expanded(child: TextField(...))` so the prefix stays visible even when unfocused or empty (do not rely on `InputDecoration.prefixText`, which hides on unfocused empty fields).

## Widget Composition & Performance
- Use `const` constructors and `const` widget instances wherever possible to minimize unnecessary rebuilds.
- Prefer tactile press feedback (subtle scale/opacity via `AnimatedScale`/`AnimatedOpacity`) over Material ink ripples.
- Decompose UI into small, focused `StatelessWidget` or `ConsumerWidget` classes. **Never** create long private `_buildSection()` helper methods returning large widget trees.
- Keep `build()` methods declarative and shallow: no business logic, no formatting calculations mixed with state mutation, and no side effects inside `build()`.
- Scope `ref.watch(...)` with `.select(...)` when a widget only depends on one field of a larger state object.

## Navigation & Bottom Bar Scope (Mandatory)
- Only top-level shell tabs (`Beranda`, `Riwayat`, `Pengaturan`) inside `StatefulShellRoute.indexedStack` may display `MihuuBottomNav`.
- **Never** show `MihuuBottomNav` inside pushed feature sub-screens or detail pages (e.g., `/pengaturan/tema` and any future nested feature routes).
- Every nested/sub-route inside a feature branch in `lib/core/router/app_router.dart` MUST set `parentNavigatorKey: rootNavigatorKey` so it renders full-screen above the shell without the bottom bar.
- Screens pushed above the shell should use normal bottom padding (e.g., `24–36px`), not extra bottom-bar clearance (`110px+`).

## 100% Offline Fonts & Assets
- Never fetch fonts over the network at runtime (no `google_fonts` runtime download).
- Bundle custom font files locally under `assets/fonts/` and declare them explicitly in `pubspec.yaml` under `flutter.fonts`. Reference only registered local font families in `lib/core/theme/`.

## Indonesian Microcopy & Formatting
- Write all user-facing text in concise, warm, natural **Bahasa Indonesia** (e.g., *"Catat transaksi"*, *"Belum ada catatan bulan ini"*, *"Total belum cocok, periksa dulu ya"*).
- **No unnecessary colons (`:`) in UI labels/legends:** Write inline metric labels cleanly without colons (e.g., `Rata-rata Rp15.000/hari`, `Total Rp25.000`, `Sisa Rp10.000`, not `Rata-rata: Rp15.000/hari`).
- Format all Rupiah figures via a shared formatter (`Rp25.000`, `-Rp15.000`, `+Rp500.000`) using `intl` with `id_ID` locale and `decimalDigits: 0`.
- Provide clear empty, loading, and recoverable error states on every screen—never leave blank screens or raw Dart exception strings in the UI.
