import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/arisan_group_entity.dart';
import '../providers/arisan_providers.dart';

class ArisanScreen extends ConsumerWidget {
  const ArisanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final groupsAsync = ref.watch(arisanGroupsProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: 4,
          bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Arisan' : 'Tambah Arisan',
          onPressed: () => _showAddGroupSheet(context, ref, isEn),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Arisan & Dues' : 'Arisan & Iuran',
            subtitle: isEn
                ? 'Track routine contributions & turn status'
                : 'Pantau setoran rutin & status giliran',
            showBack: true,
          ),
          Expanded(
            child: groupsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load arisan data.'
                      : 'Data arisan belum bisa dimuat.',
                ),
              ),
              data: (groups) {
                if (groups.isEmpty) {
                  return Center(
                    child: MihuuSurfaceCard(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.users,
                            size: 36,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isEn
                                ? 'No arisan or dues groups yet'
                                : 'Belum ada grup arisan atau iuran',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Track monthly contribution schedules with friends or family here.'
                                : 'Catat jadwal setoran bulanan bersama teman atau keluarga di sini.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          MihuuButton(
                            label: isEn
                                ? 'Create First Group'
                                : 'Buat Grup Pertama',
                            icon: LucideIcons.plus,
                            variant: MihuuButtonVariant.soft,
                            onPressed: () =>
                                _showAddGroupSheet(context, ref, isEn),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                var totalPaidAll = 0;
                for (final g in groups) {
                  totalPaidAll += g.totalContributed;
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.wallet,
                            size: 20,
                            color: ds.incomeColor,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isEn
                                  ? 'Total contributed'
                                  : 'Total yang sudah masuk',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(totalPaidAll),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: ds.incomeColor,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final group in groups) ...[
                      _ArisanGroupCard(group: group, isEn: isEn),
                      const SizedBox(height: 10),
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

  Future<void> _showAddGroupSheet(
    BuildContext context,
    WidgetRef ref,
    bool isEn,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddArisanGroupSheet(isEn: isEn),
    );
  }
}

class _AddArisanGroupSheet extends ConsumerStatefulWidget {
  const _AddArisanGroupSheet({required this.isEn});

  final bool isEn;

  @override
  ConsumerState<_AddArisanGroupSheet> createState() =>
      _AddArisanGroupSheetState();
}

class _AddArisanGroupSheetState extends ConsumerState<_AddArisanGroupSheet> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _membersCtrl = TextEditingController(text: '10');
  final _cyclesCtrl = TextEditingController(text: '10');
  final _dueDayCtrl = TextEditingController(text: '10');
  final _notesCtrl = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _membersCtrl.dispose();
    _cyclesCtrl.dispose();
    _dueDayCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final isEn = widget.isEn;
    final name = _nameCtrl.text.trim();
    final amount =
        int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final members = int.tryParse(_membersCtrl.text.trim()) ?? 1;
    final cycles = int.tryParse(_cyclesCtrl.text.trim()) ?? members;
    final dueDay = int.tryParse(_dueDayCtrl.text.trim()) ?? 1;

    if (name.isEmpty || amount <= 0) {
      showMihuuToast(
        context,
        isEn
            ? 'Enter a valid group name and contribution amount.'
            : 'Isi nama grup dan nominal setoran yang valid ya.',
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(arisanRepositoryProvider).addGroup(
            name: name.length > 120 ? name.substring(0, 120) : name,
            contributionAmount: amount,
            memberCount: members < 1 ? 1 : members,
            totalCycles: cycles < 1 ? 1 : cycles,
            dueDay: dueDay.clamp(1, 31),
            notes: _notesCtrl.text,
          );
      if (mounted) Navigator.of(context).pop();
    } on Exception catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showMihuuToast(
          context,
          isEn
              ? 'Failed to save group. Please try again.'
              : 'Gagal menyimpan grup. Coba lagi ya.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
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
              isEn ? 'Add Arisan / Dues' : 'Tambah Arisan / Iuran',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _nameCtrl,
              label: isEn ? 'Group name' : 'Nama grup',
              hint: isEn
                  ? 'e.g. Family Arisan / House Dues'
                  : 'Mis. Arisan Keluarga / Iuran Kos',
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _amountCtrl,
              label: isEn
                  ? 'Contribution amount (Rp)'
                  : 'Nominal setoran (Rp)',
              hint: '100.000',
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MihuuTextField(
                    controller: _membersCtrl,
                    label: isEn ? 'Members' : 'Anggota',
                    hint: '10',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MihuuTextField(
                    controller: _cyclesCtrl,
                    label: isEn ? 'Total rounds' : 'Total putaran',
                    hint: '10',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MihuuTextField(
                    controller: _dueDayCtrl,
                    label: isEn ? 'Due day' : 'Tgl bayar',
                    hint: '10',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _notesCtrl,
              label: isEn ? 'Note (optional)' : 'Catatan (opsional)',
              hint: isEn
                  ? 'Transfer to treasurer account'
                  : 'Transfer ke rekening bendahara',
            ),
            const SizedBox(height: 16),
            MihuuButton(
              label: isEn ? 'Save Group' : 'Simpan Grup',
              icon: LucideIcons.check,
              expand: true,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ArisanGroupCard extends ConsumerWidget {
  const _ArisanGroupCard({required this.group, required this.isEn});

  final ArisanGroupEntity group;
  final bool isEn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? '${CurrencyFormatter.format(group.contributionAmount)}/mo • Day ${group.dueDay} • ${group.memberCount} members'
                          : '${CurrencyFormatter.format(group.contributionAmount)}/bln • Tgl ${group.dueDay} • ${group.memberCount} orang',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              MihuuChip(
                label: isEn
                    ? (group.hasReceivedTurn ? 'Received' : 'Pending')
                    : (group.hasReceivedTurn ? 'Sudah Dapat' : 'Belum Dapat'),
                selected: group.hasReceivedTurn,
                onTap: () => ref
                    .read(arisanRepositoryProvider)
                    .toggleReceivedTurn(group),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 7,
              width: double.infinity,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: group.progress,
                child: ColoredBox(
                  color: group.isCompleted
                      ? ds.incomeColor
                      : theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  isEn
                      ? '${group.paidCycles}/${group.totalCycles} paid • Total ${CurrencyFormatter.format(group.totalContributed)}'
                      : '${group.paidCycles}/${group.totalCycles} setoran • Masuk ${CurrencyFormatter.format(group.totalContributed)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (group.notes != null && group.notes!.isNotEmpty)
                const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MihuuButton(
                  label: isEn
                      ? (group.isCompleted ? 'Completed' : 'Log Payment +1')
                      : (group.isCompleted ? 'Selesai' : 'Catat Setoran +1'),
                  icon: group.isCompleted
                      ? LucideIcons.circleCheck
                      : LucideIcons.plus,
                  height: 38,
                  variant: group.isCompleted
                      ? MihuuButtonVariant.soft
                      : MihuuButtonVariant.primary,
                  onPressed: group.isCompleted
                      ? null
                      : () async {
                          await ref
                              .read(arisanRepositoryProvider)
                              .recordCyclePayment(group);
                          if (context.mounted) {
                            showMihuuToast(
                              context,
                              isEn
                                  ? 'Payment for ${group.name} recorded!'
                                  : 'Setoran ${group.name} tercatat!',
                            );
                          }
                        },
                ),
              ),
              const SizedBox(width: 8),
              MihuuIconButton(
                icon: LucideIcons.trash2,
                tooltip: isEn ? 'Delete group' : 'Hapus grup',
                size: 38,
                iconSize: 17,
                color: ds.expenseColor,
                onPressed: () async {
                  final ok = await showMihuuConfirmDialog(
                    context,
                    title: isEn
                        ? 'Delete "${group.name}"?'
                        : 'Hapus "${group.name}"?',
                    message: isEn
                        ? 'This arisan progress record will be removed.'
                        : 'Catatan progres arisan ini akan dihapus.',
                  );
                  if (ok) {
                    await ref
                        .read(arisanRepositoryProvider)
                        .deleteGroup(group.id);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
