import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/card_entity.dart';
import 'card_icon_helper.dart';
import 'wallet_card_surface.dart';

const String _maskedAmount = 'Rp••••••';
const Color _negativeBalanceTint = Color(0xFFFFD6DC);
const Color _incomeTint = Color(0xFFA7F3D0);
const Color _expenseTint = Color(0xFFFECDD3);

class CardVisualTile extends ConsumerWidget {
  const CardVisualTile({
    super.key,
    required this.summary,
    required this.onTap,
    this.onMoreTap,
    this.balanceShare,
    this.balanceHidden = false,
  });

  final CardBalanceSummary summary;
  final VoidCallback onTap;
  final VoidCallback? onMoreTap;
  final double? balanceShare;
  final bool balanceHidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isEn = ref.watch(
      userProfileProvider.select((p) => p.language == AppLanguage.en),
    );
    final card = summary.card;
    final accent = Color(card.colorHex);
    final balance = summary.currentBalance;
    final share = balanceShare;
    final sharePercent = share != null ? (share * 100).round() : null;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: WalletCardSurface(
        accentColor: accent,
        isHidden: card.isHidden,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    cardIconFromKey(card.iconKey),
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              card.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (card.isDefault) ...[
                            const SizedBox(width: 6),
                            _CardBadge(label: isEn ? 'Primary' : 'Utama'),
                          ],
                          if (card.isHidden) ...[
                            const SizedBox(width: 6),
                            _CardBadge(
                              label: isEn ? 'Hidden' : 'Tersembunyi',
                              icon: LucideIcons.eyeOff,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        card.kind.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.76),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                MihuuIconButton(
                  icon: LucideIcons.ellipsisVertical,
                  tooltip: isEn ? 'Wallet options' : 'Opsi dompet',
                  size: 34,
                  iconSize: 17,
                  bordered: false,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  color: Colors.white,
                  onPressed: onMoreTap ?? onTap,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  isEn ? 'Current balance' : 'Saldo saat ini',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.74),
                  ),
                ),
                if (sharePercent != null && !balanceHidden) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$sharePercent%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            SafeCurrencyText(
              balanceHidden ? _maskedAmount : CurrencyFormatter.format(balance),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
                color: balance < 0 && !balanceHidden
                    ? _negativeBalanceTint
                    : Colors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (share != null && !balanceHidden) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 3.5,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final clamped = share.clamp(0.0, 1.0);
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: constraints.maxWidth * clamped,
                              child: ColoredBox(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.14),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _CashflowItem(
                    icon: LucideIcons.arrowDownLeft,
                    iconColor: _incomeTint,
                    label: isEn ? 'Income' : 'Masuk',
                    value: balanceHidden
                        ? _maskedAmount
                        : CurrencyFormatter.format(summary.totalIncome),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CashflowItem(
                    icon: LucideIcons.arrowUpRight,
                    iconColor: _expenseTint,
                    label: isEn ? 'Expense' : 'Keluar',
                    value: balanceHidden
                        ? _maskedAmount
                        : CurrencyFormatter.format(summary.totalExpense),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBadge extends StatelessWidget {
  const _CardBadge({
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: Colors.white),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CashflowItem extends StatelessWidget {
  const _CashflowItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 13, color: iconColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
