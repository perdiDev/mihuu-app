import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../widgets/color_customizer_sheet.dart';
import '../widgets/theme_preview_card.dart';

class ThemeStudioScreen extends ConsumerWidget {
  const ThemeStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final activePreset = themeState.activePreset;
    final activeCustomization = themeState.customizationFor(activePreset);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuThemedScaffold(
      appBar: AppBar(title: const Text('Studio Tema Mihuu')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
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
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pilih Tema (6 Gaya)',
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
                  onTap: () {
                    ref.read(appThemeProvider.notifier).selectPreset(preset);
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            ColorCustomizerPanel(preset: activePreset),
          ],
        ),
      ),
    );
  }
}
