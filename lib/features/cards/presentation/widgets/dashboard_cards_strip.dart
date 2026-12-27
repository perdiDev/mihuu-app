import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../providers/card_providers.dart';
import '../providers/paylater_providers.dart';
import 'card_icon_helper.dart';
import 'wallet_card_surface.dart';

const String _maskedAmount = 'Rp••••••';
const Color _negativeBalanceTint = Color(0xFFFFD6DC);

class DashboardCardsStrip extends ConsumerWidget {
  const DashboardCardsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(cardBalanceSummariesProvider);
    final paylaterSummaries = ref.watch(paylaterAccountSummariesProvider);
    final paylaterBillByCardId = {
      for (final item in paylaterSummaries) item.cardId: item.totalUnpaidBill,
    };
    final isEn = ref.watch(
      userProfileProvider.select((p) => p.language == AppLanguage.en),
    );
    final balanceHidden = ref.watch(
      userProfileProvider.select((p) => p.balanceHidden),
    );
    final theme = Theme.of(context);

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
            height: 112,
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
              height: 112,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: summaries.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  if (index == summaries.length) {
                    return SizedBox(
                      width: 84,
                      child: MihuuPressable(
                        onTap: () => context.push('/kartu'),
                        pressedScale: 0.96,
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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
                      ),
                    );
                  }

                  final summary = summaries[index];
                  final card = summary.card;
                  final isPaylater = card.isPaylater;
                  final accent = Color(card.colorHex);
                  final amount = isPaylater
                      ? -(paylaterBillByCardId[card.id] ?? 0)
                      : summary.currentBalance;
                  final badgeLabel = isPaylater
                      ? (amount < 0 ? (isEn ? 'Bill' : 'Tagihan') : 'PayLater')
                      : card.kind.label;
                  final amountColor = !balanceHidden && amount < 0
                      ? _negativeBalanceTint
                      : Colors.white;

                  return MihuuPressable(
                    onTap: () => context.push(
                      isPaylater
                          ? '/paylater-detail?cardId=${card.id}'
                          : '/kartu',
                    ),
                    pressedScale: 0.97,
                    child: SizedBox(
                      width: 176,
                      child: WalletCardSurface(
                        accentColor: accent,
                        isHidden: card.isHidden,
                        padding: const EdgeInsets.all(13),
                        borderRadius: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.2),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Icon(
                                    cardIconFromKey(card.iconKey),
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  badgeLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (card.isHidden) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    LucideIcons.eyeOff,
                                    size: 12,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ],
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                SafeCurrencyText(
                                  balanceHidden
                                      ? _maskedAmount
                                      : CurrencyFormatter.format(amount),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: amountColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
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
