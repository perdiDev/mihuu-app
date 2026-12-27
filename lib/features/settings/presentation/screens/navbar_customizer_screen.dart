import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/router/bottom_nav_icon_helper.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

class NavbarCustomizerScreen extends ConsumerWidget {
  const NavbarCustomizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeIds = ref.watch(
      userProfileProvider.select((state) => state.bottomNavItemIds),
    );
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final normalizedIds = BottomNavConfig.normalizeIds(activeIds);
    final availableItems = BottomNavConfig.allItems
        .where((item) => !normalizedIds.contains(item.id.name))
        .toList(growable: false);
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Customize Navbar' : 'Kustomisasi Navbar',
            subtitle: isEn
                ? 'Choose 3–6 navigation tabs & arrange them your way'
                : 'Pilih 3–6 navigasi & atur urutannya sesukamu',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
              children: [
                _SectionHeaderRow(
                  title: isEn
                      ? 'Active on Navbar (${normalizedIds.length}/${BottomNavConfig.maxItems})'
                      : 'Aktif di Navbar (${normalizedIds.length}/${BottomNavConfig.maxItems})',
                  onReset: () async {
                    await ref
                        .read(userProfileProvider.notifier)
                        .resetBottomNavLayout();
                    if (context.mounted) {
                      showMihuuToast(
                        context,
                        isEn
                            ? 'Navbar layout reset to default (5 tabs).'
                            : 'Susunan navbar dikembalikan ke bawaan (5 tab).',
                      );
                    }
                  },
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    isEn
                        ? 'Hold & drag the grip icon to reorder. Home is always shown; Settings is locked at the end when active.'
                        : 'Tahan & geser ikon garis untuk mengurutkan. Beranda selalu tampil; Pengaturan otomatis terkunci di akhir jika aktif.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: normalizedIds.length,
                  onReorderItem: (oldIndex, newIndex) {
                    if (normalizedIds[oldIndex] ==
                        BottomNavTabId.pengaturan.name) {
                      return;
                    }
                    final next = List<String>.from(normalizedIds);
                    final item = next.removeAt(oldIndex);
                    next.insert(newIndex, item);
                    HapticFeedback.selectionClick();
                    ref
                        .read(userProfileProvider.notifier)
                        .setBottomNavItemIds(next);
                  },
                  itemBuilder: (context, index) {
                    final id = normalizedIds[index];
                    final meta = BottomNavConfig.findById(id);
                    if (meta == null) {
                      return SizedBox.shrink(key: ValueKey(id));
                    }
                    return Padding(
                      key: ValueKey(id),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ActiveNavTile(
                        meta: meta,
                        index: index,
                        isEn: isEn,
                        canRemove: !meta.locked &&
                            normalizedIds.length > BottomNavConfig.minItems,
                        onRemove: () {
                          if (meta.locked) return;
                          if (normalizedIds.length <=
                              BottomNavConfig.minItems) {
                            showMihuuToast(
                              context,
                              isEn
                                  ? 'Minimum ${BottomNavConfig.minItems} navigation tabs on navbar.'
                                  : 'Minimal ${BottomNavConfig.minItems} navigasi di navbar ya.',
                            );
                            return;
                          }
                          HapticFeedback.selectionClick();
                          final next = List<String>.from(normalizedIds)
                            ..remove(id);
                          ref
                              .read(userProfileProvider.notifier)
                              .setBottomNavItemIds(next);
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    isEn
                        ? 'Additional Options (${availableItems.length})'
                        : 'Opsi Tambahan (${availableItems.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    isEn
                        ? 'Add other pages for quick access from the navbar.'
                        : 'Tambahkan halaman lain untuk cepat diakses dari navbar.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (availableItems.isEmpty)
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      isEn
                          ? 'All navigation options are already active on the navbar.'
                          : 'Semua opsi navigasi sudah aktif di navbar.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  for (final meta in availableItems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AvailableNavTile(
                        meta: meta,
                        isEn: isEn,
                        canAdd: normalizedIds.length < BottomNavConfig.maxItems,
                        onAdd: () {
                          if (normalizedIds.length >=
                              BottomNavConfig.maxItems) {
                            showMihuuToast(
                              context,
                              isEn
                                  ? 'Maximum ${BottomNavConfig.maxItems} navigation tabs on navbar.'
                                  : 'Maksimal ${BottomNavConfig.maxItems} navigasi di navbar ya.',
                            );
                            return;
                          }
                          HapticFeedback.selectionClick();
                          final next = List<String>.from(normalizedIds)
                            ..add(meta.id.name);
                          ref
                              .read(userProfileProvider.notifier)
                              .setBottomNavItemIds(next);
                        },
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeaderRow extends StatelessWidget {
  const _SectionHeaderRow({
    required this.title,
    required this.onReset,
  });

  final String title;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Spacer(),
        MihuuPressable(
          onTap: onReset,
          child: Text(
            'Reset',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveNavTile extends StatelessWidget {
  const _ActiveNavTile({
    required this.meta,
    required this.index,
    required this.isEn,
    required this.canRemove,
    required this.onRemove,
  });

  final BottomNavItemMeta meta;
  final int index;
  final bool isEn;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPinnedEnd = meta.id == BottomNavTabId.pengaturan;
    return MihuuSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          if (isPinnedEnd)
            Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                LucideIcons.lock,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            )
          else
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  LucideIcons.gripVertical,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(width: 4),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              iconForBottomNavTab(meta.id),
              size: 18,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.localizedLabel(isEn: isEn),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  meta.localizedDescription(isEn: isEn),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (meta.locked)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                LucideIcons.lock,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            )
          else
            MihuuIconButton(
              icon: LucideIcons.minus,
              tooltip: canRemove
                  ? (isEn ? 'Remove from navbar' : 'Hapus dari navbar')
                  : (isEn ? 'Minimum 3 tabs' : 'Minimal 3 navigasi'),
              size: 36,
              iconSize: 16,
              color: canRemove
                  ? colorScheme.error
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _AvailableNavTile extends StatelessWidget {
  const _AvailableNavTile({
    required this.meta,
    required this.isEn,
    required this.canAdd,
    required this.onAdd,
  });

  final BottomNavItemMeta meta;
  final bool isEn;
  final bool canAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return MihuuSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              iconForBottomNavTab(meta.id),
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.localizedLabel(isEn: isEn),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  meta.localizedDescription(isEn: isEn),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          MihuuIconButton(
            icon: LucideIcons.plus,
            tooltip: canAdd
                ? (isEn ? 'Add to navbar' : 'Tambahkan ke navbar')
                : (isEn ? 'Maximum 6 tabs' : 'Maksimal 6 navigasi'),
            size: 36,
            iconSize: 16,
            color: canAdd
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
