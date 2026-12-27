import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/card_entity.dart';
import '../providers/paylater_providers.dart';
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
    final paylaterSummary = card.isPaylater
        ? ref.watch(paylaterAccountByCardIdProvider(card.id))
        : null;
    final balance = card.isPaylater
        ? (paylaterSummary?.availableLimit ?? card.creditLimit)
        : summary.currentBalance;
    final share = card.isPaylater
        ? paylaterSummary?.utilizationRatio
        : balanceShare;
    final sharePercent = share != null ? (share * 100).round() : null;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Stack(
        children: [
          WalletCardSurface(
            accentColor: accent,
            isHidden: card.isHidden,
            borderRadius: 26,
            topRightNotchSize: 60,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 172),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 54),
                    child: Row(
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
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Text(
                            card.isPaylater
                                ? (isEn ? 'Available limit' : 'Limit tersedia')
                                : (isEn ? 'Current balance' : 'Saldo saat ini'),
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
                                card.isPaylater
                                    ? 'Terpakai $sharePercent%'
                                    : '$sharePercent%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      SafeCurrencyText(
                        balanceHidden
                            ? _maskedAmount
                            : CurrencyFormatter.format(balance),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.7,
                          color: balance < 0 && !balanceHidden
                              ? _negativeBalanceTint
                              : Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (share != null && !balanceHidden) ...[
                        const SizedBox(height: 10),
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
                                          color: Colors.white
                                              .withValues(alpha: 0.88),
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
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (card.isPaylater) ...[
                            Expanded(
                              child: _CashflowItem(
                                icon: LucideIcons.creditCard,
                                iconColor: _expenseTint,
                                label: isEn ? 'Used' : 'Terpakai',
                                value: balanceHidden
                                    ? _maskedAmount
                                    : CurrencyFormatter.format(
                                        paylaterSummary?.usedLimit ?? 0,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _CashflowItem(
                                icon: LucideIcons.shieldCheck,
                                iconColor: _incomeTint,
                                label: 'Limit',
                                value: balanceHidden
                                    ? _maskedAmount
                                    : CurrencyFormatter.format(
                                        card.creditLimit,
                                      ),
                              ),
                            ),
                          ] else ...[
                            Expanded(
                              child: _CashflowItem(
                                icon: LucideIcons.arrowDownLeft,
                                iconColor: _incomeTint,
                                label: isEn ? 'Income' : 'Masuk',
                                value: balanceHidden
                                    ? _maskedAmount
                                    : CurrencyFormatter.format(
                                        summary.totalIncome,
                                      ),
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
                                    : CurrencyFormatter.format(
                                        summary.totalExpense,
                                      ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Tooltip(
              message: isEn ? 'Wallet options' : 'Opsi dompet',
              child: MihuuPressable(
                onTap: onMoreTap ?? onTap,
                pressedScale: 0.92,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFF181A20),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.arrowUpRight,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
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
