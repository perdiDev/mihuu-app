import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/time_capsule_entity.dart';
import '../providers/time_capsule_providers.dart';

class TimeCapsuleScreen extends ConsumerWidget {
  const TimeCapsuleScreen({super.key});

  static final _dateFmt = DateFormat('d MMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final capsulesAsync = ref.watch(timeCapsulesProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final activeDateFmt = isEn ? DateFormat('d MMM yyyy', 'en_US') : _dateFmt;

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 12),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Write New Capsule' : 'Tulis Kapsul Baru',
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
          MihuuHeader(
            title: isEn ? 'Time Capsule' : 'Kapsul Waktu',
            subtitle: isEn
                ? 'Messages & financial goals for your future self'
                : 'Pesan & target finansial untuk dirimu di masa depan',
            showBack: true,
          ),
          Expanded(
            child: capsulesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Failed to load time capsules.'
                      : 'Gagal memuat kapsul waktu.',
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
                          Icon(
                            LucideIcons.lock,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isEn
                                ? 'No time capsules yet'
                                : 'Belum ada kapsul waktu',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Write a note for 3, 6, or 12 months ahead. It stays locked until the unlock date.'
                                : 'Tulis pesan untuk 3, 6, atau 12 bulan ke depan. Pesan akan terkunci hingga tanggal dibuka.',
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
                      dateFmt: activeDateFmt,
                      isEn: isEn,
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
    required this.isEn,
    required this.onDelete,
  });

  final TimeCapsuleEntity capsule;
  final DateTime now;
  final DateFormat dateFmt;
  final bool isEn;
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
                          ? (isEn
                              ? 'Unlocked since ${dateFmt.format(capsule.unlockAt.toLocal())}'
                              : 'Terbuka sejak ${dateFmt.format(capsule.unlockAt.toLocal())}')
                          : (isEn
                              ? 'Locked • opens ${dateFmt.format(capsule.unlockAt.toLocal())} ($daysLeft days left)'
                              : 'Terkunci • dibuka ${dateFmt.format(capsule.unlockAt.toLocal())} ($daysLeft hari lagi)'),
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
                tooltip: isEn ? 'Delete' : 'Hapus',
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
              isEn
                  ? 'Financial goal: ${CurrencyFormatter.format(capsule.targetAmount!)}'
                  : 'Target finansial: ${CurrencyFormatter.format(capsule.targetAmount!)}',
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
                isEn
                    ? 'Message is hidden until the unlock date arrives.'
                    : 'Isi pesan disembunyikan sampai tanggal buka tiba.',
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
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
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
              isEn ? 'Create New Time Capsule' : 'Buat Kapsul Waktu Baru',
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
                  label: isEn ? '$m months' : '$m bulan',
                  selected: _monthsAhead == m,
                  onTap: () => setState(() => _monthsAhead = m),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _titleCtrl,
              label: isEn ? 'Capsule title' : 'Judul kapsul',
              hint: isEn
                  ? 'e.g. Letter to my year-end self'
                  : 'Mis. Surat untuk diriku akhir tahun',
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _messageCtrl,
              label: isEn ? 'Message to yourself' : 'Pesan untuk dirimu sendiri',
              hint: isEn
                  ? 'Write your financial hopes and reminders...'
                  : 'Tulis harapan dan pengingat keuanganmu...',
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _targetCtrl,
              label: isEn
                  ? 'Financial goal (optional, Rp)'
                  : 'Target finansial (opsional, Rp)',
              hint: isEn ? 'e.g. 5000000' : 'Mis. 5000000',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 14),
            MihuuButton(
              label: isEn
                  ? 'Lock Capsule ($_monthsAhead months)'
                  : 'Kunci Kapsul ($_monthsAhead bulan)',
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
