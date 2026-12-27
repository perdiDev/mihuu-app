import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_balance_frame.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/rolling_currency_text.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

class BalanceSummaryCard extends ConsumerWidget {
  const BalanceSummaryCard({
    super.key,
    required this.monthLabel,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
    this.title,
    this.badgeIcon,
    this.accentColor,
    this.incomeLabel,
    this.expenseLabel,
    this.incomeIcon,
    this.expenseIcon,
    this.showFlowSigns = true,
    this.swapFlowColors = false,
    this.enableTiltSheen = true,
    this.onTapIncome,
    this.onTapExpense,
  });

  final String monthLabel;
  final int balance;
  final int totalIncome;
  final int totalExpense;
  final String? title;
  final IconData? badgeIcon;
  final Color? accentColor;
  final String? incomeLabel;
  final String? expenseLabel;
  final IconData? incomeIcon;
  final IconData? expenseIcon;
  final bool showFlowSigns;
  final bool swapFlowColors;
  final bool enableTiltSheen;
  final VoidCallback? onTapIncome;
  final VoidCallback? onTapExpense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isHidden = ref.watch(
      userProfileProvider.select((state) => state.balanceHidden),
    );
    final amountFontScale = ref.watch(
      userProfileProvider.select((state) => state.amountFontScale),
    );
    final reduceMotion = ref.watch(
      userProfileProvider.select((state) => state.reduceMotion),
    );
    final language = ref.watch(
      userProfileProvider.select((state) => state.language),
    );
    final s = AppStrings.of(language);
    final resolvedAccent = accentColor ?? theme.colorScheme.primary;

    return MihuuBalanceFrame(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      enableTiltSheen: enableTiltSheen,
      reduceMotion: reduceMotion,
      accentTint: accentColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (badgeIcon != null) ...[
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: resolvedAccent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    badgeIcon,
                    size: 13,
                    color: resolvedAccent,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title ?? s.dashBalanceThisMonth,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  monthLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(minScaleFactor: 0.85, maxScaleFactor: 1.25),
                    ),
                    child: RollingBalanceRichText(
                      balance: balance,
                      hidden: isHidden,
                      amountFontScale: amountFontScale,
                      reduceMotion: reduceMotion,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              MihuuIconButton(
                icon: isHidden ? LucideIcons.eyeOff : LucideIcons.eye,
                tooltip: isHidden ? s.dashShowBalance : s.dashHideBalance,
                size: 36,
                iconSize: 18,
                bordered: false,
                backgroundColor:
                    theme.colorScheme.onSurface.withValues(alpha: 0.06),
                color: theme.colorScheme.onSurfaceVariant,
                onPressed: () => ref
                    .read(userProfileProvider.notifier)
                    .toggleBalanceHidden(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            thickness: 1,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: onTapIncome != null
                    ? MihuuPressable(
                        pressedScale: 0.96,
                        onTap: onTapIncome,
                        child: _FlowStat(
                          label: incomeLabel ?? s.dashIncome,
                          amount: totalIncome,
                          isIncome: true,
                          showSign: showFlowSigns,
                          hidden: isHidden,
                          reduceMotion: reduceMotion,
                          accentColor:
                              swapFlowColors ? ds.expenseColor : ds.incomeColor,
                          icon: incomeIcon ?? LucideIcons.arrowDownLeft,
                        ),
                      )
                    : _FlowStat(
                        label: incomeLabel ?? s.dashIncome,
                        amount: totalIncome,
                        isIncome: true,
                        showSign: showFlowSigns,
                        hidden: isHidden,
                        reduceMotion: reduceMotion,
                        accentColor:
                            swapFlowColors ? ds.expenseColor : ds.incomeColor,
                        icon: incomeIcon ?? LucideIcons.arrowDownLeft,
                      ),
              ),
              Container(
                width: 1,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              ),
              Expanded(
                child: onTapExpense != null
                    ? MihuuPressable(
                        pressedScale: 0.96,
                        onTap: onTapExpense,
                        child: _FlowStat(
                          label: expenseLabel ?? s.dashExpense,
                          amount: totalExpense,
                          isIncome: false,
                          showSign: showFlowSigns,
                          hidden: isHidden,
                          reduceMotion: reduceMotion,
                          accentColor:
                              swapFlowColors ? ds.incomeColor : ds.expenseColor,
                          icon: expenseIcon ?? LucideIcons.arrowUpRight,
                        ),
                      )
                    : _FlowStat(
                        label: expenseLabel ?? s.dashExpense,
                        amount: totalExpense,
                        isIncome: false,
                        showSign: showFlowSigns,
                        hidden: isHidden,
                        reduceMotion: reduceMotion,
                        accentColor:
                            swapFlowColors ? ds.incomeColor : ds.expenseColor,
                        icon: expenseIcon ?? LucideIcons.arrowUpRight,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowStat extends StatelessWidget {
  const _FlowStat({
    required this.label,
    required this.amount,
    required this.isIncome,
    this.showSign = true,
    required this.hidden,
    required this.reduceMotion,
    required this.accentColor,
    required this.icon,
  });

  final String label;
  final int amount;
  final bool isIncome;
  final bool showSign;
  final bool hidden;
  final bool reduceMotion;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sign = showSign ? (isIncome ? '+' : '-') : 'Rp';

    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15, color: accentColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              hidden
                  ? Text(
                      '$sign ••••',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    )
                  : SafeCurrencyText(
                      showSign
                          ? CurrencyFormatter.formatSigned(
                              amount,
                              isIncome: isIncome,
                            )
                          : CurrencyFormatter.format(amount),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
