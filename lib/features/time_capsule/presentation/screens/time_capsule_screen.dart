import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/time_capsule_entity.dart';
import '../providers/time_capsule_providers.dart';

class TimeCapsuleScreen extends ConsumerWidget {
  const TimeCapsuleScreen({super.key});

  static final _dateFmt = DateFormat('d MMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capsulesAsync = ref.watch(timeCapsulesProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 12),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: 'Tulis Kapsul Baru',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _TimeCapsuleFormSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Kapsul Waktu',
            subtitle: 'Pesan & target finansial untuk dirimu di masa depan',
            showBack: true,
          ),
          Expanded(
            child: capsulesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Text('Gagal memuat kapsul waktu.'),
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
                            LucideIcons.lock,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada kapsul waktu',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tulis pesan untuk 3, 6, atau 12 bulan ke depan. Pesan akan terkunci hingga tanggal dibuka.',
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
                    final capsule = items[index];
                    return _CapsuleCard(
                      capsule: capsule,
                      now: now,
                      dateFmt: _dateFmt,
                      onDelete: () async {
                        await ref
                            .read(timeCapsuleRepositoryProvider)
                            .deleteCapsule(capsule.id);
                      },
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

class _CapsuleCard extends StatelessWidget {
  const _CapsuleCard({
    required this.capsule,
    required this.now,
    required this.dateFmt,
    required this.onDelete,
  });

  final TimeCapsuleEntity capsule;
  final DateTime now;
  final DateFormat dateFmt;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = capsule.isUnlocked(now);
    final daysLeft = capsule.daysRemaining(now);

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  unlocked ? LucideIcons.mailOpen : LucideIcons.lock,
                  color: theme.colorScheme.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      capsule.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      unlocked
                          ? 'Terbuka sejak ${dateFmt.format(capsule.unlockAt.toLocal())}'
                          : 'Terkunci • dibuka ${dateFmt.format(capsule.unlockAt.toLocal())} ($daysLeft hari lagi)',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: unlocked
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.trash2,
                tooltip: 'Hapus',
                size: 34,
                iconSize: 16,
                bordered: false,
                backgroundColor: Colors.transparent,
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (capsule.targetAmount != null && capsule.targetAmount! > 0) ...[
            Text(
              'Target finansial: ${CurrencyFormatter.format(capsule.targetAmount!)}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
          ],
          if (unlocked)
            Text(
              capsule.message,
              style: theme.textTheme.bodyMedium,
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Isi pesan disembunyikan sampai tanggal buka tiba.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeCapsuleFormSheet extends ConsumerStatefulWidget {
  const _TimeCapsuleFormSheet();

  @override
  ConsumerState<_TimeCapsuleFormSheet> createState() =>
      _TimeCapsuleFormSheetState();
}

class _TimeCapsuleFormSheetState extends ConsumerState<_TimeCapsuleFormSheet> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  int _monthsAhead = 3;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _targetCtrl.dispose();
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
              'Buat Kapsul Waktu Baru',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [3, 6, 12].map((m) {
                return MihuuChip(
                  label: '$m bulan',
                  selected: _monthsAhead == m,
                  onTap: () => setState(() => _monthsAhead = m),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _titleCtrl,
              label: 'Judul kapsul',
              hint: 'Mis. Surat untuk diriku akhir tahun',
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _messageCtrl,
              label: 'Pesan untuk dirimu sendiri',
              hint: 'Tulis harapan dan pengingat keuanganmu...',
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _targetCtrl,
              label: 'Target finansial (opsional, Rp)',
              hint: 'Mis. 5000000',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 14),
            MihuuButton(
              label: 'Kunci Kapsul ($_monthsAhead bulan)',
              icon: LucideIcons.lock,
              expand: true,
              onPressed: () async {
                final now = DateTime.now();
                final unlockAt = DateTime(
                  now.year,
                  now.month + _monthsAhead,
                  now.day,
                  now.hour,
                  now.minute,
                );
                final rawTarget =
                    _targetCtrl.text.replaceAll(RegExp(r'\D'), '');
                final targetAmount =
                    rawTarget.isEmpty ? null : int.tryParse(rawTarget);
                try {
                  await ref
                      .read(timeCapsuleRepositoryProvider)
                      .createCapsule(
                        title: _titleCtrl.text,
                        message: _messageCtrl.text,
                        targetAmount: targetAmount,
                        unlockAt: unlockAt,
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
