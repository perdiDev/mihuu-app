import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/circular_theme_reveal.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../widgets/color_customizer_sheet.dart';
import '../widgets/theme_preview_card.dart';

class ThemeStudioScreen extends ConsumerWidget {
  const ThemeStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final activePreset = themeState.activePreset;
    final activeCustomization = themeState.customizationFor(activePreset);
    final appearanceMode = themeState.appearanceMode;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuThemedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
        children: [
          const MihuuHeader(
            title: 'Studio Tema Mihuu',
            subtitle: 'Pilih gaya, mode, dan warna favoritmu',
            showBack: true,
            padding: EdgeInsets.fromLTRB(4, 14, 4, 14),
          ),
          Text(
            'Pratinjau Langsung',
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
            onSelect: (mode) {
              ref.read(appThemeProvider.notifier).selectAppearanceMode(mode);
            },
          ),
          const SizedBox(height: 12),
          _FontFamilySelector(
            selectedFont: themeState.fontFamily,
            onSelect: (font) {
              ref.read(appThemeProvider.notifier).selectFontFamily(font);
            },
          ),
          const SizedBox(height: 12),
          _NavbarLabelSelector(
            showLabels: themeState.showNavLabels,
            onChanged: (show) {
              ref.read(appThemeProvider.notifier).setShowNavLabels(show);
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pilih Tema (${MihuuThemePreset.values.length} Gaya)',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Ketuk untuk pakai',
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
    required this.onSelect,
  });

  final MihuuFontFamily selectedFont;
  final ValueChanged<MihuuFontFamily> onSelect;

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
            'Font Aplikasi',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Semua font tersimpan offline di perangkat',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final font in MihuuFontFamily.values)
                MihuuChip(
                  label: font.displayName,
                  icon: LucideIcons.type,
                  selected: selectedFont == font,
                  onTap: () => onSelect(font),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            selectedFont.subtitle,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavbarLabelSelector extends StatelessWidget {
  const _NavbarLabelSelector({
    required this.showLabels,
    required this.onChanged,
  });

  final bool showLabels;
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
            'Label Bottom Navbar',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Tampilkan atau sembunyikan teks di bawah ikon navigasi',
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
                label: 'Ikon saja',
                icon: LucideIcons.eyeOff,
                selected: !showLabels,
                onTap: () => onChanged(false),
              ),
              MihuuChip(
                label: 'Tampilkan teks',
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
    required this.onSelect,
  });

  final MihuuAppearanceMode selectedMode;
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
            'Mode Tampilan',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Atur terang atau gelap untuk semua tema',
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
