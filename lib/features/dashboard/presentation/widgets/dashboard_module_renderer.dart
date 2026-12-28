import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../domain/entities/dashboard_module_config.dart';
import 'dashboard_empty_state.dart';
import 'dashboard_layout_tokens.dart';
import 'recent_transactions_section.dart';
import 'stacked_balance_card_deck.dart';

class QuickInboxBannerCard extends StatelessWidget {
  const QuickInboxBannerCard({
    super.key,
    required this.draftCount,
    required this.isEn,
    required this.onTap,
  });

  final int draftCount;
  final bool isEn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (draftCount <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DashboardLayoutTokens.horizontalPadding,
        0,
        DashboardLayoutTokens.horizontalPadding,
        DashboardLayoutTokens.sectionGap,
      ),
      child: MihuuPressable(
        onTap: onTap,
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(
                LucideIcons.inbox,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEn
                      ? '$draftCount quick draft(s) waiting to be sorted'
                      : '$draftCount draf cepat menunggu dirapikan',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StreakStatusBar extends ConsumerWidget {
  const StreakStatusBar({
    super.key,
    required this.isEn,
    required this.onOpenCommandPalette,
  });

  final bool isEn;
  final VoidCallback onOpenCommandPalette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(streakBadgeSummaryProvider);
    final theme = Theme.of(context);

    return streakAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (streak) => Padding(
        padding: const EdgeInsets.fromLTRB(
          DashboardLayoutTokens.horizontalPadding,
          0,
          DashboardLayoutTokens.horizontalPadding,
          DashboardLayoutTokens.sectionGap,
        ),
        child: Row(
          children: [
            Expanded(
              child: MihuuPressable(
                onTap: () => context.push('/lencana'),
                child: MihuuSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.flame,
                        size: 17,
                        color: Color(0xFFD9822B),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isEn
                              ? '${streak.currentStreak}-day streak'
                              : '${streak.currentStreak} hari streak',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${streak.unlockedCount}/${streak.badges.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            MihuuIconButton(
              icon: LucideIcons.coins,
              tooltip: isEn ? 'Savings Goals' : 'Celengan Target',
              size: 38,
              iconSize: 18,
              color: theme.colorScheme.primary,
              onPressed: () => context.push('/tabungan'),
            ),
            const SizedBox(width: 8),
            MihuuIconButton(
              icon: LucideIcons.repeat,
              tooltip: isEn ? 'Recurring Transactions' : 'Transaksi Berulang',
              size: 38,
              iconSize: 18,
              color: theme.colorScheme.primary,
              onPressed: () => context.push('/berulang'),
            ),
            const SizedBox(width: 8),
            MihuuIconButton(
              icon: LucideIcons.search,
              tooltip: isEn ? 'Universal Search' : 'Pencarian Universal',
              size: 38,
              iconSize: 18,
              color: theme.colorScheme.primary,
              onPressed: onOpenCommandPalette,
            ),
          ],
        ),
      ),
    );
  }
}

IconData quickActionIconFor(String id) => switch (id) {
      'top_merchant' => LucideIcons.store,
      'tips' => LucideIcons.lightbulb,
      'promo' => LucideIcons.calculator,
      'cash_counter' => LucideIcons.banknote,
      'date_jar' => LucideIcons.heart,
      'shopping' => LucideIcons.shoppingCart,
      'vault' => LucideIcons.vault,
      'capsule' => LucideIcons.lock,
      'quick_inbox' => LucideIcons.inbox,
      'arisan' => LucideIcons.users,
      'savings' => LucideIcons.coins,
      'reconcile' => LucideIcons.scale,
      'price_book' => LucideIcons.tag,
      'cards' => LucideIcons.creditCard,
      'debts' => LucideIcons.handCoins,
      'recurring' => LucideIcons.repeat,
      'templates' => LucideIcons.zap,
      'warranty' => LucideIcons.shieldCheck,
      'subscriptions' => LucideIcons.radar,
      'cooling_off' => LucideIcons.hourglass,
      'decision_helper' => LucideIcons.dices,
      'worth_it' => LucideIcons.star,
      'special_dates' => LucideIcons.partyPopper,
      'tags' => LucideIcons.hash,
      'badges' => LucideIcons.trophy,
      'coupons' => LucideIcons.gift,
      _ => LucideIcons.zap,
    };

class PinnedQuickActionsBar extends StatelessWidget {
  const PinnedQuickActionsBar({
    super.key,
    required this.actionIds,
    required this.isEn,
    required this.onCustomize,
    this.showLabel = true,
    this.columns = 1,
  });

  final List<String> actionIds;
  final bool isEn;
  final VoidCallback onCustomize;
  final bool showLabel;
  final int columns;

  Widget _buildActionItem(
    BuildContext context,
    QuickActionMeta action, {
    bool iconTile = false,
    bool expandTile = false,
  }) {
    final label = action.localizedLabel(isEn: isEn);
    if (!showLabel) {
      if (iconTile) {
        return Tooltip(
          message: label,
          child: MihuuPressable(
            onTap: () => context.push(action.route),
            pressedScale: 0.94,
            child: Container(
              width: expandTile ? null : 56,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MihuuDesignSystem.of(context)
                    .cardBackground
                    .withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: MihuuDesignSystem.of(context)
                      .cardBorder
                      .withValues(alpha: 0.6),
                  width: 1,
                ),
              ),
              child: Icon(
                quickActionIconFor(action.id),
                size: 20,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        );
      }
      return MihuuIconButton(
        icon: quickActionIconFor(action.id),
        tooltip: label,
        size: 42,
        iconSize: 19,
        onPressed: () => context.push(action.route),
      );
    }
    return MihuuButton(
      label: label,
      icon: quickActionIconFor(action.id),
      variant: MihuuButtonVariant.secondary,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      onPressed: () => context.push(action.route),
    );
  }

  Widget _buildCustomizeButton(
    BuildContext context, {
    bool iconTile = false,
    bool expandTile = false,
  }) {
    final theme = Theme.of(context);
    final tooltip = isEn ? 'Customize shortcuts' : 'Atur pintasan';
    final bg = theme.colorScheme.primary.withValues(alpha: 0.1);
    final fg = theme.colorScheme.primary;
    if (iconTile) {
      return Tooltip(
        message: tooltip,
        child: MihuuPressable(
          onTap: onCustomize,
          pressedScale: 0.94,
          child: Container(
            width: expandTile ? null : 56,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.24),
                width: 1,
              ),
            ),
            child: Icon(
              LucideIcons.slidersHorizontal,
              size: 18,
              color: fg,
            ),
          ),
        ),
      );
    }
    return MihuuIconButton(
      icon: LucideIcons.slidersHorizontal,
      tooltip: tooltip,
      size: showLabel ? 40 : 42,
      iconSize: 16,
      backgroundColor: bg,
      color: fg,
      onPressed: onCustomize,
    );
  }

  Widget _buildRow(List<Widget> items, {bool expanded = false}) {
    return Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          if (expanded) Expanded(child: items[i]) else items[i],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = actionIds
        .map(DashboardModules.findAction)
        .whereType<QuickActionMeta>()
        .toList(growable: false);
    if (actions.isEmpty) return const SizedBox.shrink();

    if (columns >= 2 && actions.length > 1) {
      final useIconTile = !showLabel;
      final totalCols = (actions.length + 1 + 1) ~/ 2;
      final minScrollWidth = totalCols * 56.0 + (totalCols - 1) * 8.0;

      return Padding(
        padding: const EdgeInsets.only(bottom: DashboardLayoutTokens.sectionGap),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth =
                constraints.maxWidth - (DashboardLayoutTokens.horizontalPadding * 2);
            final expandTiles =
                useIconTile && availableWidth.isFinite && minScrollWidth <= availableWidth;

            final customizeButton = _buildCustomizeButton(
              context,
              iconTile: useIconTile,
              expandTile: expandTiles,
            );
            final firstRow = <Widget>[];
            final secondRow = <Widget>[];
            for (var i = 0; i < actions.length; i++) {
              final item = _buildActionItem(
                context,
                actions[i],
                iconTile: useIconTile,
                expandTile: expandTiles,
              );
              if (i.isEven) {
                firstRow.add(item);
              } else {
                secondRow.add(item);
              }
            }
            if (firstRow.length <= secondRow.length) {
              firstRow.add(customizeButton);
            } else {
              secondRow.add(customizeButton);
            }

            if (expandTiles) {
              while (secondRow.length < firstRow.length) {
                secondRow.add(const SizedBox(height: 48));
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DashboardLayoutTokens.horizontalPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildRow(firstRow, expanded: true),
                    const SizedBox(height: 8),
                    _buildRow(secondRow, expanded: true),
                  ],
                ),
              );
            }

            return _HorizontalScrollFade(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: DashboardLayoutTokens.horizontalPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildRow(firstRow),
                    const SizedBox(height: 8),
                    _buildRow(secondRow),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    final customizeButton = _buildCustomizeButton(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DashboardLayoutTokens.sectionGap),
      child: SizedBox(
        height: showLabel ? 42 : 44,
        child: _HorizontalScrollFade(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: DashboardLayoutTokens.horizontalPadding,
            ),
            itemCount: actions.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == actions.length) {
                return customizeButton;
              }
              return _buildActionItem(context, actions[index]);
            },
          ),
        ),
      ),
    );
  }
}

class _HorizontalScrollFade extends StatefulWidget {
  const _HorizontalScrollFade({required this.child});

  final Widget child;

  @override
  State<_HorizontalScrollFade> createState() => _HorizontalScrollFadeState();
}

class _HorizontalScrollFadeState extends State<_HorizontalScrollFade> {
  bool _showLeftFade = false;
  bool _showRightFade = false;

  void _updateFromMetrics(ScrollMetrics metrics) {
    if (metrics.axis != Axis.horizontal) return;
    final showLeft = metrics.pixels > 2;
    final showRight = metrics.pixels < (metrics.maxScrollExtent - 2);
    if (showLeft != _showLeftFade || showRight != _showRightFade) {
      setState(() {
        _showLeftFade = showLeft;
        _showRightFade = showRight;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _updateFromMetrics(notification.metrics);
        return false;
      },
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) {
          _updateFromMetrics(notification.metrics);
          return false;
        },
        child: widget.child,
      ),
    );

    if (!_showLeftFade && !_showRightFade) {
      return child;
    }

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          _showLeftFade ? Colors.transparent : Colors.black,
          Colors.black,
          Colors.black,
          _showRightFade ? Colors.transparent : Colors.black,
        ],
        stops: const [0.0, 0.14, 0.86, 1.0],
      ).createShader(bounds),
      child: child,
    );
  }
}

class RecentTransactionsModule extends StatelessWidget {
  const RecentTransactionsModule({
    super.key,
    required this.activeCardId,
    required this.activeDeckItem,
    required this.transactions,
    required this.compact,
    required this.hideAmount,
    required this.reduceMotion,
    required this.isEn,
    required this.onAddFirst,
    required this.onSeeAll,
    required this.onTapTransaction,
    required this.onDeleteTransaction,
  });

  final int? activeCardId;
  final BalanceDeckItem activeDeckItem;
  final List<TransactionEntity> transactions;
  final bool compact;
  final bool hideAmount;
  final bool reduceMotion;
  final bool isEn;
  final VoidCallback onAddFirst;
  final VoidCallback onSeeAll;
  final ValueChanged<TransactionEntity> onTapTransaction;
  final ValueChanged<TransactionEntity> onDeleteTransaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DashboardLayoutTokens.majorGap),
      child: AnimatedSize(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: activeCardId == null && transactions.isEmpty
              ? KeyedSubtree(
                  key: const ValueKey<int?>(null),
                  child: DashboardEmptyState(onAddFirst: onAddFirst),
                )
              : transactions.isEmpty
                  ? KeyedSubtree(
                      key: ValueKey<int?>(activeCardId),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DashboardLayoutTokens.horizontalPadding,
                        ),
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 22,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                activeDeckItem.badgeIcon ??
                                    LucideIcons.creditCard,
                                size: 20,
                                color: activeDeckItem.accentColor ??
                                    theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  isEn
                                      ? 'No transactions on ${activeDeckItem.title} this month.'
                                      : 'Belum ada transaksi di kartu ${activeDeckItem.title} bulan ini.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : KeyedSubtree(
                      key: ValueKey<int?>(activeCardId),
                      child: RecentTransactionsSection(
                        transactions: transactions,
                        compact: compact,
                        hideAmount: hideAmount,
                        onSeeAll: onSeeAll,
                        onTapTransaction: onTapTransaction,
                        onDeleteTransaction: onDeleteTransaction,
                      ),
                    ),
        ),
      ),
    );
  }
}
