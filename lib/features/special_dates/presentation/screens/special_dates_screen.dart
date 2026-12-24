import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/special_date_entity.dart';
import '../providers/special_dates_providers.dart';

class SpecialDatesScreen extends ConsumerWidget {
  const SpecialDatesScreen({super.key});

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datesAsync = ref.watch(specialDatesProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 12),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: 'Tambah Tanggal Spesial',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _SpecialDateFormSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Tanggal Spesial',
            subtitle: 'Banner perayaan otomatis muncul di Beranda',
            showBack: true,
          ),
          Expanded(
            child: datesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Text('Gagal memuat tanggal spesial.'),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.partyPopper,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada tanggal spesial',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tambahkan ulang tahun, anniversary, atau wisuda beserta pesan khususmu.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isToday = item.matchesDate(now);
                    final daysLeft = item.daysUntil(now);
                    return MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${item.day}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.primary,
                                    height: 1.0,
                                  ),
                                ),
                                Text(
                                  _months[(item.month - 1).clamp(0, 11)],
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isToday
                                      ? 'Hari ini!'
                                      : '${item.kind.label} • $daysLeft hari lagi',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isToday
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MihuuIconButton(
                            icon: LucideIcons.trash2,
                            tooltip: 'Hapus',
                            size: 36,
                            iconSize: 17,
                            bordered: false,
                            backgroundColor: Colors.transparent,
                            onPressed: () async {
                              await ref
                                  .read(specialDatesRepositoryProvider)
                                  .deleteSpecialDate(item.id);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecialDateFormSheet extends ConsumerStatefulWidget {
  const _SpecialDateFormSheet();

  @override
  ConsumerState<_SpecialDateFormSheet> createState() =>
      _SpecialDateFormSheetState();
}

class _SpecialDateFormSheetState extends ConsumerState<_SpecialDateFormSheet> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  SpecialDateKind _kind = SpecialDateKind.birthday;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tambah Tanggal Spesial',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SpecialDateKind.values.map((kind) {
                return MihuuChip(
                  label: kind.label,
                  selected: _kind == kind,
                  onTap: () => setState(() => _kind = kind),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _titleCtrl,
              label: 'Judul perayaan',
              hint: 'Mis. Selamat Ulang Tahun Sayang!',
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _messageCtrl,
              label: 'Pesan khusus di Beranda',
              hint: 'Tulis ucapan hangat yang akan muncul hari itu',
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            MihuuButton(
              label: 'Tanggal: ${_selectedDate.day}/${_selectedDate.month}',
              icon: LucideIcons.calendar,
              variant: MihuuButtonVariant.soft,
              expand: true,
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null && mounted) {
                  setState(() => _selectedDate = picked);
                }
              },
            ),
            const SizedBox(height: 14),
            MihuuButton(
              label: 'Simpan Tanggal',
              icon: LucideIcons.check,
              expand: true,
              onPressed: () async {
                try {
                  await ref
                      .read(specialDatesRepositoryProvider)
                      .addSpecialDate(
                        title: _titleCtrl.text,
                        kind: _kind,
                        month: _selectedDate.month,
                        day: _selectedDate.day,
                        message: _messageCtrl.text,
                      );
                  if (context.mounted) Navigator.of(context).pop();
                } on ArgumentError catch (e) {
                  if (context.mounted) {
                    showMihuuToast(context, e.message.toString());
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
