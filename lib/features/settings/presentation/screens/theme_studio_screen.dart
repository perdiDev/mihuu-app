import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/circular_theme_reveal.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/color_customizer_sheet.dart';
import '../widgets/theme_preview_card.dart';

class ThemeStudioScreen extends ConsumerWidget {
  const ThemeStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final activePreset = themeState.activePreset;
    final activeCustomization = themeState.customizationFor(activePreset);
    final appearanceMode = themeState.appearanceMode;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuThemedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
        children: [
          MihuuHeader(
            title: isEn ? 'Mihuu Theme Studio' : 'Studio Tema Mihuu',
            subtitle: isEn
                ? 'Choose your favorite style, mode, and colors'
                : 'Pilih gaya, mode, dan warna favoritmu',
            showBack: true,
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 14),
          ),
          Text(
            isEn ? 'Live Preview' : 'Pratinjau Langsung',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ThemePreviewCard(
            preset: activePreset,
            customization: activeCustomization,
            isActive: true,
            isSelected: true,
            isLarge: true,
          ),
          const SizedBox(height: 16),
          _AppearanceModeSelector(
            selectedMode: appearanceMode,
            isEn: isEn,
            onSelect: (mode) {
              ref.read(appThemeProvider.notifier).selectAppearanceMode(mode);
            },
          ),
          const SizedBox(height: 12),
          _FontFamilySelector(
            selectedFont: themeState.fontFamily,
            isEn: isEn,
            onSelect: (font) {
              ref.read(appThemeProvider.notifier).selectFontFamily(font);
            },
          ),
          const SizedBox(height: 12),
          _NavbarLabelSelector(
            showLabels: themeState.showNavLabels,
            isEn: isEn,
            onChanged: (show) {
              ref.read(appThemeProvider.notifier).setShowNavLabels(show);
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  isEn
                      ? 'Choose Theme (${MihuuThemePreset.values.length} Styles)'
                      : 'Pilih Tema (${MihuuThemePreset.values.length} Gaya)',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                isEn ? 'Tap to apply' : 'Ketuk untuk pakai',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: MihuuThemePreset.values.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 146,
            ),
            itemBuilder: (context, index) {
              final preset = MihuuThemePreset.values[index];
              final isActive = preset == activePreset;
              return ThemePreviewCard(
                preset: preset,
                customization: themeState.customizationFor(preset),
                isActive: isActive,
                isSelected: isActive,
                onTapAt: (globalPos) {
                  if (isActive) return;
                  final scope = CircularThemeRevealScope.of(context);
                  if (scope != null) {
                    scope.revealFrom(
                      globalPos,
                      () => ref
                          .read(appThemeProvider.notifier)
                          .selectPreset(preset),
                    );
                  } else {
                    ref.read(appThemeProvider.notifier).selectPreset(preset);
                  }
                },
              );
            },
          ),
          const SizedBox(height: 20),
          ColorCustomizerPanel(preset: activePreset),
        ],
      ),
    );
  }
}

class _FontFamilySelector extends StatelessWidget {
  const _FontFamilySelector({
    required this.selectedFont,
    required this.isEn,
    required this.onSelect,
  });

  final MihuuFontFamily selectedFont;
  final bool isEn;
  final ValueChanged<MihuuFontFamily> onSelect;

  void _openFontDrawer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FontPickerSheet(
        initialFont: selectedFont,
        onSelect: onSelect,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _openFontDrawer(context),
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Aa',
                style: TextStyle(
                  fontFamily: selectedFont.familyName,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'App Font' : 'Font Aplikasi',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? '${selectedFont.displayName} • ${MihuuFontFamily.values.length} options'
                        : '${selectedFont.displayName} • ${MihuuFontFamily.values.length} pilihan',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFamily: selectedFont.familyName,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _FontPickerSheet extends ConsumerStatefulWidget {
  const _FontPickerSheet({
    required this.initialFont,
    required this.onSelect,
  });

  final MihuuFontFamily initialFont;
  final ValueChanged<MihuuFontFamily> onSelect;

  @override
  ConsumerState<_FontPickerSheet> createState() => _FontPickerSheetState();
}

class _FontPickerSheetState extends ConsumerState<_FontPickerSheet> {
  late MihuuFontFamily _selectedFont;

  @override
  void initState() {
    super.initState();
    _selectedFont = widget.initialFont;
  }

  void _handleSelect(MihuuFontFamily font) {
    if (_selectedFont == font) return;
    setState(() => _selectedFont = font);
    widget.onSelect(font);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final isEn = language == AppLanguage.en;
    final s = AppStrings.of(language);
    final maxHeight = MediaQuery.of(context).size.height * 0.8;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn ? 'Choose App Font' : 'Pilih Font Aplikasi',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEn
                              ? 'All fonts are stored offline on your device'
                              : 'Semua font tersimpan offline di perangkat',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        isEn ? 'Done' : 'Selesai',
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn
                          ? 'Preview: ${_selectedFont.displayName}'
                          : 'Pratinjau: ${_selectedFont.displayName}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        fontFamily: _selectedFont.familyName,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.dashboardBalanceThisMonth,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFamily: _selectedFont.familyName,
                      ),
                    ),
                    Text(
                      'Rp 2.450.000',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFamily: _selectedFont.familyName,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEn
                          ? 'Iced coffee • Daily finance notes in Mihuu'
                          : 'Kopi susu • Catatan keuangan harian Mihuu',
                      style: textTheme.bodySmall?.copyWith(
                        fontFamily: _selectedFont.familyName,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(
              height: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                itemCount: MihuuFontFamily.values.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final font = MihuuFontFamily.values[index];
                  final selected = _selectedFont == font;
                  return _FontOptionTile(
                    font: font,
                    selected: selected,
                    onTap: () => _handleSelect(font),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontOptionTile extends StatelessWidget {
  const _FontOptionTile({
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final MihuuFontFamily font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = selected
        ? colorScheme.primaryContainer.withValues(alpha: 0.65)
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.35);
    final borderColor = selected
        ? colorScheme.primary
        : colorScheme.outlineVariant.withValues(alpha: 0.6);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primary.withValues(alpha: 0.14)
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Aa',
                style: TextStyle(
                  fontFamily: font.familyName,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    font.displayName,
                    style: TextStyle(
                      fontFamily: font.familyName,
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    font.subtitle,
                    style: TextStyle(
                      fontFamily: font.familyName,
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(
                LucideIcons.circleCheck,
                size: 20,
                color: colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class _NavbarLabelSelector extends StatelessWidget {
  const _NavbarLabelSelector({
    required this.showLabels,
    required this.isEn,
    required this.onChanged,
  });

  final bool showLabels;
  final bool isEn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'Bottom Navbar Labels' : 'Label Bottom Navbar',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isEn
                ? 'Show or hide text below navigation icons'
                : 'Tampilkan atau sembunyikan teks di bawah ikon navigasi',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MihuuChip(
                label: isEn ? 'Icons only' : 'Ikon saja',
                icon: LucideIcons.eyeOff,
                selected: !showLabels,
                onTap: () => onChanged(false),
              ),
              MihuuChip(
                label: isEn ? 'Show labels' : 'Tampilkan teks',
                icon: LucideIcons.eye,
                selected: showLabels,
                onTap: () => onChanged(true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppearanceModeSelector extends StatelessWidget {
  const _AppearanceModeSelector({
    required this.selectedMode,
    required this.isEn,
    required this.onSelect,
  });

  final MihuuAppearanceMode selectedMode;
  final bool isEn;
  final ValueChanged<MihuuAppearanceMode> onSelect;

  static IconData _iconFor(MihuuAppearanceMode mode) {
    return switch (mode) {
      MihuuAppearanceMode.system => LucideIcons.sparkles,
      MihuuAppearanceMode.light => LucideIcons.sun,
      MihuuAppearanceMode.dark => LucideIcons.moon,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'Appearance Mode' : 'Mode Tampilan',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isEn
                ? 'Set light or dark mode across all themes'
                : 'Atur terang atau gelap untuk semua tema',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in MihuuAppearanceMode.values)
                MihuuChip(
                  label: mode.displayName,
                  icon: _iconFor(mode),
                  selected: selectedMode == mode,
                  onTap: () => onSelect(mode),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
