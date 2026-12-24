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
    final totalFlow = totalIncome + totalExpense;
    final incomeRatio = totalFlow > 0 ? totalIncome / totalFlow : 0.0;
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
          const SizedBox(height: 18),
          _CashflowRatioBar(
            incomeRatio: incomeRatio,
            hasFlow: totalFlow > 0,
            incomeColor: ds.incomeColor,
            expenseColor: ds.expenseColor,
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
                          label: s.dashIncome,
                          amount: totalIncome,
                          isIncome: true,
                          hidden: isHidden,
                          reduceMotion: reduceMotion,
                          accentColor: ds.incomeColor,
                          icon: LucideIcons.arrowDownLeft,
                        ),
                      )
                    : _FlowStat(
                        label: s.dashIncome,
                        amount: totalIncome,
                        isIncome: true,
                        hidden: isHidden,
                        reduceMotion: reduceMotion,
                        accentColor: ds.incomeColor,
                        icon: LucideIcons.arrowDownLeft,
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
                          label: s.dashExpense,
                          amount: totalExpense,
                          isIncome: false,
                          hidden: isHidden,
                          reduceMotion: reduceMotion,
                          accentColor: ds.expenseColor,
                          icon: LucideIcons.arrowUpRight,
                        ),
                      )
                    : _FlowStat(
                        label: s.dashExpense,
                        amount: totalExpense,
                        isIncome: false,
                        hidden: isHidden,
                        reduceMotion: reduceMotion,
                        accentColor: ds.expenseColor,
                        icon: LucideIcons.arrowUpRight,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CashflowRatioBar extends StatelessWidget {
  const _CashflowRatioBar({
    required this.incomeRatio,
    required this.hasFlow,
    required this.incomeColor,
    required this.expenseColor,
  });

  final double incomeRatio;
  final bool hasFlow;
  final Color incomeColor;
  final Color expenseColor;

  @override
  Widget build(BuildContext context) {
    if (!hasFlow) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 6,
          width: double.infinity,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
      );
    }

    final incomeFlex = (incomeRatio * 100).round().clamp(0, 100);
    final expenseFlex = 100 - incomeFlex;

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            if (incomeFlex > 0)
              Expanded(
                flex: incomeFlex,
                child: ColoredBox(color: incomeColor),
              ),
            if (incomeFlex > 0 && expenseFlex > 0)
              const SizedBox(width: 3),
            if (expenseFlex > 0)
              Expanded(
                flex: expenseFlex,
                child: ColoredBox(color: expenseColor.withValues(alpha: 0.85)),
              ),
          ],
        ),
      ),
    );
  }
}

class _FlowStat extends StatelessWidget {
  const _FlowStat({
    required this.label,
    required this.amount,
    required this.isIncome,
    required this.hidden,
    required this.reduceMotion,
    required this.accentColor,
    required this.icon,
  });

  final String label;
  final int amount;
  final bool isIncome;
  final bool hidden;
  final bool reduceMotion;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sign = isIncome ? '+' : '-';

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
                      CurrencyFormatter.formatSigned(
                        amount,
                        isIncome: isIncome,
                      ),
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
