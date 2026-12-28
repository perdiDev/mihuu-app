import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../dashboard/domain/entities/dashboard_module_config.dart';
import '../../../dashboard/presentation/widgets/dashboard_module_renderer.dart';
import '../providers/user_profile_provider.dart';

enum _DashboardCustomizerTab {
  cards,
  shortcuts,
}

class DashboardCustomizerScreen extends ConsumerStatefulWidget {
  const DashboardCustomizerScreen({super.key});

  @override
  ConsumerState<DashboardCustomizerScreen> createState() =>
      _DashboardCustomizerScreenState();
}

class _DashboardCustomizerScreenState
    extends ConsumerState<DashboardCustomizerScreen> {
  _DashboardCustomizerTab _activeTab = _DashboardCustomizerTab.cards;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final isEn = profile.language == AppLanguage.en;
    final order = profile.dashboardCardOrder;
    final hidden = profile.hiddenDashboardCards;
    final pinned = profile.pinnedQuickActions;
    final showLabel = profile.pinnedActionsShowLabel;
    final columns = profile.pinnedActionsColumns;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Home Layout' : 'Tata Letak Beranda',
            subtitle: isEn
                ? 'Reorder, hide cards & arrange favorite shortcuts'
                : 'Urutkan, sembunyikan kartu & atur pintasan favorit',
            showBack: true,
          ),
          _CustomizerSegmentedTabs(
            activeTab: _activeTab,
            shortcutsLabel: isEn ? 'Shortcuts' : 'Pintasan',
            cardsLabel: isEn ? 'Home Cards' : 'Kartu Beranda',
            onChanged: (nextTab) => setState(() => _activeTab = nextTab),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _activeTab == _DashboardCustomizerTab.shortcuts
                  ? _buildShortcutsTab(
                      context: context,
                      isEn: isEn,
                      pinned: pinned,
                      showLabel: showLabel,
                      columns: columns,
                      theme: theme,
                      ds: ds,
                    )
                  : _buildCardsTab(
                      context: context,
                      isEn: isEn,
                      order: order,
                      hidden: hidden.toSet(),
                      theme: theme,
                      ds: ds,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutsTab({
    required BuildContext context,
    required bool isEn,
    required List<String> pinned,
    required bool showLabel,
    required int columns,
    required ThemeData theme,
    required MihuuDesignSystem ds,
  }) {
    final activeActions = pinned
        .map(DashboardModules.findAction)
        .whereType<QuickActionMeta>()
        .toList(growable: false);
    final inactiveActions = DashboardModules.allQuickActions
        .where((a) => !pinned.contains(a.id))
        .toList(growable: false);

    Widget buildChip(QuickActionMeta action, bool isActive) {
      return MihuuChip(
        key: ValueKey('shortcut_${action.id}_$isActive'),
        label: action.localizedLabel(isEn: isEn),
        icon: quickActionIconFor(action.id),
        selected: isActive,
        onTap: () {
          HapticFeedback.selectionClick();
          final next = List<String>.from(pinned);
          if (isActive) {
            next.remove(action.id);
          } else {
            next.add(action.id);
          }
          ref.read(userProfileProvider.notifier).setPinnedQuickActions(next);
        },
      );
    }

    return ListView(
      key: const ValueKey('tab_shortcuts'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      children: [
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    isEn ? 'Pinned Shortcuts' : 'Pintasan Sematan',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  MihuuPressable(
                    onTap: () async {
                      await ref
                          .read(userProfileProvider.notifier)
                          .resetPinnedQuickActions();
                      if (context.mounted) {
                        showMihuuToast(
                          context,
                          isEn
                              ? 'Pinned shortcuts reset to default.'
                              : 'Pintasan sematan dikembalikan ke bawaan.',
                        );
                      }
                    },
                    child: Text(
                      'Reset',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                isEn
                    ? 'Pick favorite features to show on Home with no limit.'
                    : 'Pilih fitur favorit untuk ditampilkan di Beranda tanpa batas jumlah.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              _ToggleOptionRow(
                title: isEn ? 'Icon Only' : 'Hanya Ikon',
                subtitle: isEn
                    ? 'Show icons without text labels'
                    : 'Tampilkan ikon saja tanpa teks label',
                value: !showLabel,
                onChanged: (iconOnly) {
                  HapticFeedback.selectionClick();
                  ref
                      .read(userProfileProvider.notifier)
                      .setPinnedActionsShowLabel(!iconOnly);
                },
              ),
              const SizedBox(height: 10),
              _ToggleOptionRow(
                title: isEn ? 'Single Row' : 'Satu Baris',
                subtitle: isEn
                    ? 'Arrange shortcuts in a single column'
                    : 'Susun pintasan dalam satu kolom',
                value: columns == 1,
                onChanged: (singleRow) {
                  HapticFeedback.selectionClick();
                  ref
                      .read(userProfileProvider.notifier)
                      .setPinnedActionsColumns(singleRow ? 1 : 2);
                },
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: ds.cardBorder.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 14),
              Text(
                isEn ? 'Active' : 'Aktif',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isEn
                    ? 'Hold & drag the grip icon to reorder.'
                    : 'Tahan & geser ikon garis untuk mengubah urutan.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topLeft,
                child: activeActions.isEmpty
                    ? Padding(
                        key: const ValueKey('active_empty'),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          isEn
                              ? 'No active shortcuts yet'
                              : 'Belum ada pintasan aktif',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        proxyDecorator: (child, index, animation) {
                          return Material(
                            type: MaterialType.transparency,
                            child: child,
                          );
                        },
                        itemCount: activeActions.length,
                        onReorderItem: (oldIndex, newIndex) {
                          final next =
                              activeActions.map((a) => a.id).toList();
                          final item = next.removeAt(oldIndex);
                          next.insert(newIndex, item);
                          HapticFeedback.selectionClick();
                          ref
                              .read(userProfileProvider.notifier)
                              .setPinnedQuickActions(next);
                        },
                        itemBuilder: (context, index) {
                          final action = activeActions[index];
                          return Container(
                            key: ValueKey('active_row_${action.id}'),
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                ReorderableDragStartListener(
                                  index: index,
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Icon(
                                      LucideIcons.gripVertical,
                                      size: 16,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  quickActionIconFor(action.id),
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    action.localizedLabel(isEn: isEn),
                                    style:
                                        theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                MihuuIconButton(
                                  icon: LucideIcons.x,
                                  tooltip: isEn
                                      ? 'Remove shortcut'
                                      : 'Hapus pintasan',
                                  size: 32,
                                  iconSize: 15,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    final next = List<String>.from(pinned)
                                      ..remove(action.id);
                                    ref
                                        .read(userProfileProvider.notifier)
                                        .setPinnedQuickActions(next);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: ds.cardBorder.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 12),
              Text(
                isEn ? 'Inactive' : 'Tidak aktif',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topLeft,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: child,
                  ),
                  child: inactiveActions.isEmpty
                      ? Padding(
                          key: const ValueKey('inactive_empty'),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            isEn
                                ? 'All shortcuts are active'
                                : 'Semua pintasan sudah aktif',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : Wrap(
                          key: ValueKey(
                            'inactive_${inactiveActions.map((a) => a.id).join(',')}',
                          ),
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final action in inactiveActions)
                              buildChip(action, false),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardsTab({
    required BuildContext context,
    required bool isEn,
    required List<String> order,
    required Set<String> hidden,
    required ThemeData theme,
    required MihuuDesignSystem ds,
  }) {
    return ListView(
      key: const ValueKey('tab_cards'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      children: [
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                isEn ? 'Home Card Order' : 'Urutan Kartu Beranda',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Spacer(),
            MihuuPressable(
              onTap: () async {
                await ref
                    .read(userProfileProvider.notifier)
                    .resetDashboardLayout();
                if (context.mounted) {
                  showMihuuToast(
                    context,
                    isEn
                        ? 'Home layout reset to default.'
                        : 'Tata letak Beranda dikembalikan ke bawaan.',
                  );
                }
              },
              child: Text(
                'Reset',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            isEn
                ? 'Hold & drag the grip icon to reorder cards.'
                : 'Tahan & geser ikon garis untuk mengubah urutan kartu.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, index, animation) {
            return Material(
              type: MaterialType.transparency,
              child: child,
            );
          },
          itemCount: order.length,
          onReorderItem: (oldIndex, newIndex) {
            final next = List<String>.from(order);
            final item = next.removeAt(oldIndex);
            next.insert(newIndex, item);
            HapticFeedback.selectionClick();
            ref
                .read(userProfileProvider.notifier)
                .setDashboardCardOrder(next);
          },
          itemBuilder: (context, index) {
            final id = order[index];
            final meta = DashboardModules.findCard(id);
            if (meta == null) {
              return SizedBox.shrink(key: ValueKey(id));
            }
            final isVisible = !hidden.contains(id);
            return Padding(
              key: ValueKey(id),
              padding: const EdgeInsets.only(bottom: 8),
              child: MihuuSurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          LucideIcons.gripVertical,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta.localizedLabel(isEn: isEn),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isVisible
                                  ? null
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            meta.localizedDescription(isEn: isEn),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    MihuuIconButton(
                      icon: isVisible ? LucideIcons.eye : LucideIcons.eyeOff,
                      tooltip: isVisible
                          ? (isEn ? 'Hide card' : 'Sembunyikan kartu')
                          : (isEn ? 'Show card' : 'Tampilkan kartu'),
                      size: 36,
                      iconSize: 17,
                      color: isVisible
                          ? theme.colorScheme.primary
                          : ds.cardBorder,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(userProfileProvider.notifier)
                            .toggleDashboardCardHidden(id);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _CustomizerSegmentedTabs extends StatelessWidget {
  const _CustomizerSegmentedTabs({
    required this.activeTab,
    required this.shortcutsLabel,
    required this.cardsLabel,
    required this.onChanged,
  });

  final _DashboardCustomizerTab activeTab;
  final String shortcutsLabel;
  final String cardsLabel;
  final ValueChanged<_DashboardCustomizerTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final items = <(_DashboardCustomizerTab, String)>[
      (_DashboardCustomizerTab.cards, cardsLabel),
      (_DashboardCustomizerTab.shortcuts, shortcutsLabel),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            for (final (tab, label) in items)
              Expanded(
                child: _SegmentPill(
                  label: label,
                  selected: tab == activeTab,
                  onTap: () {
                    if (tab == activeTab) return;
                    HapticFeedback.selectionClick();
                    onChanged(tab);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ToggleOptionRow extends StatelessWidget {
  const _ToggleOptionRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: 44,
            height: 26,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: value
                    ? theme.colorScheme.primary
                    : ds.cardBorder.withValues(alpha: 0.72),
                width: ds.borderWidth,
              ),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: value
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurfaceVariant,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
