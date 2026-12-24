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
                      Text(
                        isEn
                            ? 'Pinned Shortcuts (Max. 6)'
                            : 'Pintasan Sematan (Maks. 6)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEn
                            ? 'Pick favorite features to display in the Home quick row.'
                            : 'Pilih fitur favorit untuk ditampilkan di baris cepat Beranda.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final action in DashboardModules.allQuickActions)
                            MihuuChip(
                              label: action.localizedLabel(isEn: isEn),
                              selected: pinned.contains(action.id),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final next = List<String>.from(pinned);
                                if (next.contains(action.id)) {
                                  next.remove(action.id);
                                } else {
                                  if (next.length >= 6) {
                                    showMihuuToast(
                                      context,
                                      isEn
                                          ? 'Maximum 6 pinned shortcuts.'
                                          : 'Maksimal 6 pintasan sematan ya.',
                                    );
                                    return;
                                  }
                                  next.add(action.id);
                                }
                                ref
                                    .read(userProfileProvider.notifier)
                                    .setPinnedQuickActions(next);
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
