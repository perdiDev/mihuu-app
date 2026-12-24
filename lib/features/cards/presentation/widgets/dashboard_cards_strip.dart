import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../providers/card_providers.dart';
import 'card_icon_helper.dart';

class DashboardCardsStrip extends ConsumerWidget {
  const DashboardCardsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(cardBalanceSummariesProvider);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isEn ? 'My Cards' : 'Kartu Saya',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              MihuuPressable(
                onTap: () => context.push('/kartu'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEn ? 'Manage' : 'Kelola',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        cardsAsync.when(
          loading: () => const SizedBox(
            height: 88,
            child: Center(child: MihuuLoader(size: 18, strokeWidth: 2)),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (summaries) {
            if (summaries.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MihuuButton(
                  label: isEn ? 'Add first card' : 'Tambah kartu pertama',
                  icon: LucideIcons.creditCard,
                  variant: MihuuButtonVariant.secondary,
                  expand: true,
                  onPressed: () => context.push('/kartu'),
                ),
              );
            }

            return SizedBox(
              height: 92,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: summaries.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  if (index == summaries.length) {
                    return MihuuPressable(
                      onTap: () => context.push('/kartu'),
                      pressedScale: 0.96,
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.plus,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isEn ? 'Add' : 'Tambah',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final summary = summaries[index];
                  final card = summary.card;
                  final accent = Color(card.colorHex);
                  final balance = summary.currentBalance;

                  return MihuuPressable(
                    onTap: () => context.push('/kartu'),
                    pressedScale: 0.97,
                    child: SizedBox(
                      width: 158,
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.all(13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(
                                    cardIconFromKey(card.iconKey),
                                    color: accent,
                                    size: 15,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    card.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (card.isHidden)
                                  Icon(
                                    LucideIcons.eyeOff,
                                    size: 13,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                              ],
                            ),
                            Text(
                              CurrencyFormatter.format(balance),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: balance < 0
                                    ? ds.expenseColor
                                    : theme.colorScheme.onSurface,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
