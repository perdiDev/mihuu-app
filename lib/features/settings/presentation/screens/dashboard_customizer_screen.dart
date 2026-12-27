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

class DashboardCustomizerScreen extends ConsumerWidget {
  const DashboardCustomizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          Expanded(
            child: ListView(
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
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final activeActions = pinned
                              .map(DashboardModules.findAction)
                              .whereType<QuickActionMeta>()
                              .toList(growable: false);
                          final inactiveActions = DashboardModules
                              .allQuickActions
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
                                ref
                                    .read(userProfileProvider.notifier)
                                    .setPinnedQuickActions(next);
                              },
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        child: Text(
                                          isEn
                                              ? 'No active shortcuts yet'
                                              : 'Belum ada pintasan aktif',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      )
                                    : ReorderableListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        buildDefaultDragHandles: false,
                                        proxyDecorator:
                                            (child, index, animation) {
                                          return Material(
                                            type: MaterialType.transparency,
                                            child: child,
                                          );
                                        },
                                        itemCount: activeActions.length,
                                        onReorderItem: (oldIndex, newIndex) {
                                          final next = activeActions
                                              .map((a) => a.id)
                                              .toList();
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
                                            key: ValueKey(
                                              'active_row_${action.id}',
                                            ),
                                            margin: const EdgeInsets.only(
                                              bottom: 6,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme
                                                  .surfaceContainerHighest
                                                  .withValues(alpha: 0.45),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                ReorderableDragStartListener(
                                                  index: index,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(6),
                                                    child: Icon(
                                                      LucideIcons.gripVertical,
                                                      size: 16,
                                                      color: theme.colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                Icon(
                                                  quickActionIconFor(action.id),
                                                  size: 16,
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    action.localizedLabel(
                                                      isEn: isEn,
                                                    ),
                                                    style: theme
                                                        .textTheme.bodyMedium
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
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
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                  onPressed: () {
                                                    HapticFeedback
                                                        .selectionClick();
                                                    final next =
                                                        List<String>.from(
                                                      pinned,
                                                    )..remove(action.id);
                                                    ref
                                                        .read(
                                                          userProfileProvider
                                                              .notifier,
                                                        )
                                                        .setPinnedQuickActions(
                                                          next,
                                                        );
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
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                    opacity: anim,
                                    child: child,
                                  ),
                                  child: inactiveActions.isEmpty
                                      ? Padding(
                                          key: const ValueKey('inactive_empty'),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6,
                                          ),
                                          child: Text(
                                            isEn
                                                ? 'All shortcuts are active'
                                                : 'Semua pintasan sudah aktif',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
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
                                            for (final action
                                                in inactiveActions)
                                              buildChip(action, false),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEn ? 'Content style' : 'Tampilan isi',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MihuuChip(
                            label: isEn ? 'Icon and label' : 'Ikon dan label',
                            icon: LucideIcons.layoutList,
                            selected: showLabel,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(userProfileProvider.notifier)
                                  .setPinnedActionsShowLabel(true);
                            },
                          ),
                          MihuuChip(
                            label: isEn ? 'Icon only' : 'Ikon saja',
                            icon: LucideIcons.layoutGrid,
                            selected: !showLabel,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(userProfileProvider.notifier)
                                  .setPinnedActionsShowLabel(false);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isEn ? 'Column layout' : 'Susunan kolom',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MihuuChip(
                            label: isEn ? '1 column' : '1 kolom',
                            icon: LucideIcons.rectangleHorizontal,
                            selected: columns == 1,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(userProfileProvider.notifier)
                                  .setPinnedActionsColumns(1);
                            },
                          ),
                          MihuuChip(
                            label: isEn ? '2 columns' : '2 kolom',
                            icon: LucideIcons.columns2,
                            selected: columns == 2,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(userProfileProvider.notifier)
                                  .setPinnedActionsColumns(2);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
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
                              icon: isVisible
                                  ? LucideIcons.eye
                                  : LucideIcons.eyeOff,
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
            ),
          ),
        ],
      ),
    );
  }
}
