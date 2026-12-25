import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/home_widget_config.dart';

class WidgetCharacterSection extends StatelessWidget {
  const WidgetCharacterSection({
    super.key,
    required this.config,
    required this.onChanged,
  });

  final HomeWidgetConfig config;
  final ValueChanged<HomeWidgetConfig> onChanged;

  MihuuMascotCharacter _toMascot(HomeWidgetCharacter char) {
    return switch (char) {
      HomeWidgetCharacter.pastelCat => MihuuMascotCharacter.pastelCat,
      HomeWidgetCharacter.moonCat => MihuuMascotCharacter.moonCat,
      HomeWidgetCharacter.strawberryCat => MihuuMascotCharacter.strawberryCat,
      HomeWidgetCharacter.bear => MihuuMascotCharacter.bear,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MihuuSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tampilkan Karakter',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Maskot Mihuu muncul dan bisa dielus langsung dari widget',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: config.characterEnabled,
                onChanged: (v) =>
                    onChanged(config.copyWith(characterEnabled: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Opacity(
          opacity: config.characterEnabled ? 1.0 : 0.45,
          child: IgnorePointer(
            ignoring: !config.characterEnabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Karakter Tema',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.32,
                  children: HomeWidgetCharacter.values.map((char) {
                    final selected = config.character == char;
                    return GestureDetector(
                      onTap: () => onChanged(config.copyWith(character: char)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary.withValues(alpha: 0.08)
                              : ds.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? theme.colorScheme.primary
                                : ds.cardBorder,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MihuuAnimatedMascot(
                              character: _toMascot(char),
                              pose: MihuuMascotPose.miniBadge,
                              size: 42,
                              animate: false,
                              interactive: false,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              char.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
                const SizedBox(height: 14),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Posisi Karakter',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: HomeWidgetCharacterPosition.values.map((pos) {
                          return MihuuChip(
                            label: pos.displayName,
                            selected: config.characterPosition == pos,
                            onTap: () => onChanged(
                              config.copyWith(characterPosition: pos),
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Animasi Bergerak',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Karakter berkedip & bergoyang halus di layar utama',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: config.characterAnimated,
                            onChanged: (v) => onChanged(
                              config.copyWith(characterAnimated: v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Transparansi Karakter',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${(config.characterOpacity * 100).round()}%',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: config.characterOpacity,
                        min: 0.2,
                        max: 1.0,
                        divisions: 16,
                        onChanged: (v) => onChanged(
                          config.copyWith(characterOpacity: v),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
