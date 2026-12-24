import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/tracked_item_entity.dart';
import '../providers/tracked_items_providers.dart';

class TrackedItemsScreen extends ConsumerWidget {
  const TrackedItemsScreen({super.key});

  String _kindLabel(TrackedItemKind kind, bool isEn) {
    if (!isEn) return kind.label;
    return switch (kind) {
      TrackedItemKind.warranty => 'Warranty',
      TrackedItemKind.restock => 'Lifespan / Restock',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final itemsAsync = ref.watch(trackedItemsProvider);
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: 4,
          bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: MihuuFab(
          icon: LucideIcons.plus,
          label: isEn ? 'Add Item' : 'Catat Barang',
          onPressed: () => _showAddSheet(context, ref, isEn),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Warranty & Lifespan' : 'Garansi & Masa Pakai',
            subtitle: isEn
                ? 'Track key receipts & restock schedules'
                : 'Pantau struk barang penting & jadwal restock',
            showBack: true,
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load tracked items.'
                      : 'Daftar barang belum bisa dimuat.',
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              LucideIcons.shieldCheck,
                              size: 30,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isEn
                                ? 'No tracked items yet'
                                : 'Belum ada barang yang dilacak',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Save electronics warranties or skincare/perfume restock dates so you never miss them!'
                                : 'Simpan garansi elektronik atau jadwal restock skincare & parfum biar nggak kelewat!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          MihuuButton(
                            label: isEn ? 'Add Tracker' : 'Tambah Pelacak',
                            icon: LucideIcons.plus,
                            onPressed: () => _showAddSheet(context, ref, isEn),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final active = items.where((i) => !i.isArchived).toList();
                final archived = items.where((i) => i.isArchived).toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  children: [
                    if (active.isNotEmpty) ...[
                      Text(
                        isEn
                            ? 'Active (${active.length})'
                            : 'Aktif (${active.length})',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in active) ...[
                        _TrackedItemCard(
                          item: item,
                          isEn: isEn,
                          onToggleArchive: () => ref
                              .read(trackedItemsRepositoryProvider)
                              .setArchived(item.id, archived: true),
                          onDelete: () => _delete(context, ref, item, isEn),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                    if (archived.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        isEn
                            ? 'Archived (${archived.length})'
                            : 'Arsip (${archived.length})',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in archived) ...[
                        _TrackedItemCard(
                          item: item,
                          isEn: isEn,
                          onToggleArchive: () => ref
                              .read(trackedItemsRepositoryProvider)
                              .setArchived(item.id, archived: false),
                          onDelete: () => _delete(context, ref, item, isEn),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    TrackedItemEntity item,
    bool isEn,
  ) async {
    final ok = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'Delete tracker?' : 'Hapus pelacak?',
      message: isEn
          ? '"${item.name}" will be removed from the list.'
          : '"${item.name}" akan dihapus dari daftar.',
    );
    if (!ok || !context.mounted) return;
    await ref.read(notificationServiceProvider).cancelItemReminder(item.id);
    await ref.read(trackedItemsRepositoryProvider).deleteItem(item.id);
    if (context.mounted) {
      showMihuuToast(
        context,
        isEn ? '"${item.name}" deleted.' : '"${item.name}" dihapus.',
      );
    }
  }

  Future<void> _showAddSheet(
    BuildContext context,
    WidgetRef ref,
    bool isEn,
  ) {
    final nameCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var kind = TrackedItemKind.warranty;
    var expiryDate = DateTime.now().add(const Duration(days: 365));
    final dateFmt = DateFormat('d MMM yyyy', isEn ? 'en_US' : 'id_ID');

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final ds = MihuuDesignSystem.of(sheetContext);
            final theme = Theme.of(sheetContext);
            final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
            return Container(
              decoration: BoxDecoration(
                color: ds.cardBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isEn
                          ? 'Add Warranty / Lifespan'
                          : 'Catat Garansi / Masa Pakai',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    MihuuTextField(
                      controller: nameCtrl,
                      label: isEn ? 'Item Name' : 'Nama Barang',
                      hint: isEn
                          ? 'e.g. Earphones, Serum, Perfume'
                          : 'Mis. Earphone, Serum Wajah, Parfum',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TrackedItemKind.values.map((k) {
                        return MihuuChip(
                          label: _kindLabel(k, isEn),
                          icon: k == TrackedItemKind.warranty
                              ? LucideIcons.shieldCheck
                              : LucideIcons.refreshCw,
                          selected: kind == k,
                          onTap: () => setSheetState(() {
                            kind = k;
                            expiryDate = DateTime.now().add(
                              Duration(days: k == TrackedItemKind.warranty ? 365 : 60),
                            );
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isEn
                          ? 'Warranty End / Expected Run-out'
                          : 'Batas Garansi / Perkiraan Habis',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        MihuuChip(
                          label: dateFmt.format(expiryDate),
                          icon: LucideIcons.calendar,
                          selected: true,
                          onTap: () async {
                            final now = DateTime.now();
                            final picked = await showDatePicker(
                              context: sheetContext,
                              initialDate: expiryDate,
                              firstDate: now,
                              lastDate: DateTime(now.year + 10),
                            );
                            if (picked != null) {
                              setSheetState(() => expiryDate = picked);
                            }
                          },
                        ),
                        for (final preset in isEn
                            ? const [
                                (label: '30 d', days: 30),
                                (label: '90 d', days: 90),
                                (label: '6 mo', days: 180),
                                (label: '1 yr', days: 365),
                              ]
                            : const [
                                (label: '30 hr', days: 30),
                                (label: '90 hr', days: 90),
                                (label: '6 bln', days: 180),
                                (label: '1 thn', days: 365),
                              ])
                          MihuuChip(
                            label: preset.label,
                            selected: false,
                            onTap: () => setSheetState(
                              () => expiryDate = DateTime.now()
                                  .add(Duration(days: preset.days)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    MihuuTextField(
                      controller: noteCtrl,
                      label: isEn ? 'Note (optional)' : 'Catatan (opsional)',
                      hint: isEn
                          ? 'e.g. Store / serial number'
                          : 'Mis. Toko pembelian / no. seri',
                    ),
                    const SizedBox(height: 18),
                    MihuuButton(
                      label: isEn
                          ? 'Save & Set Reminder'
                          : 'Simpan & Pasang Pengingat',
                      icon: LucideIcons.bellRing,
                      expand: true,
                      onPressed: () async {
                        final name = nameCtrl.text.trim();
                        if (name.isEmpty) {
                          showMihuuToast(
                            sheetContext,
                            isEn
                                ? 'Item name is required.'
                                : 'Nama barang wajib diisi ya.',
                          );
                          return;
                        }
                        final id = await ref
                            .read(trackedItemsRepositoryProvider)
                            .addItem(
                              name: name,
                              kind: kind,
                              purchaseDate: DateTime.now(),
                              expiryDate: expiryDate,
                              note: noteCtrl.text,
                            );
                        await ref
                            .read(notificationServiceProvider)
                            .scheduleItemReminder(
                              itemId: id,
                              itemName: name,
                              isWarranty: kind == TrackedItemKind.warranty,
                              expiryDate: expiryDate,
                            );
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                          showMihuuToast(
                            context,
                            isEn
                                ? 'Tracker & reminder for "$name" saved.'
                                : 'Pelacak & pengingat "$name" disimpan.',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TrackedItemCard extends StatelessWidget {
  const _TrackedItemCard({
    required this.item,
    required this.isEn,
    required this.onToggleArchive,
    required this.onDelete,
  });

  final TrackedItemEntity item;
  final bool isEn;
  final VoidCallback onToggleArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMM yyyy', isEn ? 'en_US' : 'id_ID');
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final days = item.daysLeft();
    final isExpired = item.isExpired();
    final isSoon = item.isExpiringSoon();
    final isWarranty = item.kind == TrackedItemKind.warranty;
    final badgeColor = isExpired
        ? ds.expenseColor
        : isSoon
            ? const Color(0xFFD9822B)
            : ds.incomeColor;
    final statusText = isEn
        ? (isExpired
            ? (isWarranty ? 'Warranty ended' : 'Time to restock!')
            : days == 0
                ? (isWarranty ? 'Ends today' : 'Runs out today')
                : '$days days left')
        : (isExpired
            ? (isWarranty ? 'Garansi berakhir' : 'Waktunya restock!')
            : days == 0
                ? (isWarranty ? 'Berakhir hari ini' : 'Habis hari ini')
                : '$days hari lagi');
    final kindLabel = isEn
        ? (isWarranty ? 'Warranty' : 'Lifespan')
        : item.kind.label;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isWarranty ? LucideIcons.shieldCheck : LucideIcons.refreshCw,
                  size: 20,
                  color: badgeColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? '$kindLabel • until ${dateFmt.format(item.expiryDate.toLocal())}'
                          : '${item.kind.label} • s/d ${dateFmt.format(item.expiryDate.toLocal())}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusText,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (item.imagePath != null &&
              File(item.imagePath!).existsSync()) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(item.imagePath!),
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          if (item.note != null && item.note!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.note!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              MihuuChip(
                label: item.isArchived
                    ? (isEn ? 'Activate' : 'Aktifkan')
                    : (isEn ? 'Archive' : 'Arsipkan'),
                icon: item.isArchived
                    ? LucideIcons.rotateCcw
                    : LucideIcons.archive,
                selected: false,
                onTap: onToggleArchive,
              ),
              const SizedBox(width: 8),
              MihuuIconButton(
                icon: LucideIcons.trash2,
                size: 34,
                iconSize: 15,
                color: ds.expenseColor,
                tooltip: isEn ? 'Delete' : 'Hapus',
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
