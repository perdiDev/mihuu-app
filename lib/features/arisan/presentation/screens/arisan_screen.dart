import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/arisan_group_entity.dart';
import '../providers/arisan_providers.dart';

class ArisanScreen extends ConsumerWidget {
  const ArisanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          tooltip: 'Tambah Arisan',
          onPressed: () => _showAddGroupSheet(context, ref),
        ),
      ),
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Arisan & Iuran',
            subtitle: 'Pantau setoran rutin & status giliran',
            showBack: true,
          ),
          Expanded(
            child: groupsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Text('Data arisan belum bisa dimuat.'),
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
                            'Belum ada grup arisan atau iuran',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Catat jadwal setoran bulanan bersama teman atau keluarga di sini.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          MihuuButton(
                            label: 'Buat Grup Pertama',
                            icon: LucideIcons.plus,
                            variant: MihuuButtonVariant.soft,
                            onPressed: () => _showAddGroupSheet(context, ref),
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
                              'Total yang sudah masuk',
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
                      _ArisanGroupCard(group: group),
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

  Future<void> _showAddGroupSheet(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final membersCtrl = TextEditingController(text: '10');
    final cyclesCtrl = TextEditingController(text: '10');
    final dueDayCtrl = TextEditingController(text: '10');
    final notesCtrl = TextEditingController();

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final ds = MihuuDesignSystem.of(sheetCtx);
        final bottom = MediaQuery.viewInsetsOf(sheetCtx).bottom;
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
                  'Tambah Arisan / Iuran',
                  style: Theme.of(sheetCtx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                MihuuTextField(
                  controller: nameCtrl,
                  label: 'Nama grup',
                  hint: 'Mis. Arisan Keluarga / Iuran Kos',
                ),
                const SizedBox(height: 10),
                MihuuTextField(
                  controller: amountCtrl,
                  label: 'Nominal setoran (Rp)',
                  hint: '100.000',
                  keyboardType: TextInputType.number,
                  inputFormatters: const [RupiahInputFormatter()],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: MihuuTextField(
                        controller: membersCtrl,
                        label: 'Anggota',
                        hint: '10',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MihuuTextField(
                        controller: cyclesCtrl,
                        label: 'Total putaran',
                        hint: '10',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MihuuTextField(
                        controller: dueDayCtrl,
                        label: 'Tgl bayar',
                        hint: '10',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                MihuuTextField(
                  controller: notesCtrl,
                  label: 'Catatan (opsional)',
                  hint: 'Transfer ke rekening bendahara',
                ),
                const SizedBox(height: 16),
                MihuuButton(
                  label: 'Simpan Grup',
                  icon: LucideIcons.check,
                  expand: true,
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    final amount = int.tryParse(
                          amountCtrl.text.replaceAll(RegExp(r'\D'), ''),
                        ) ??
                        0;
                    final members =
                        int.tryParse(membersCtrl.text.trim()) ?? 1;
                    final cycles =
                        int.tryParse(cyclesCtrl.text.trim()) ?? members;
                    final dueDay = int.tryParse(dueDayCtrl.text.trim()) ?? 1;

                    if (name.isEmpty || amount <= 0) {
                      showMihuuToast(
                        sheetCtx,
                        'Isi nama grup dan nominal setoran yang valid ya.',
                      );
                      return;
                    }

                    await ref.read(arisanRepositoryProvider).addGroup(
                          name: name,
                          contributionAmount: amount,
                          memberCount: members < 1 ? 1 : members,
                          totalCycles: cycles < 1 ? 1 : cycles,
                          dueDay: dueDay.clamp(1, 31),
                          notes: notesCtrl.text,
                        );
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ArisanGroupCard extends ConsumerWidget {
  const _ArisanGroupCard({required this.group});

  final ArisanGroupEntity group;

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
                      '${CurrencyFormatter.format(group.contributionAmount)}/bln • Tgl ${group.dueDay} • ${group.memberCount} orang',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              MihuuChip(
                label: group.hasReceivedTurn ? 'Sudah Dapat' : 'Belum Dapat',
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
                  '${group.paidCycles}/${group.totalCycles} setoran • Masuk ${CurrencyFormatter.format(group.totalContributed)}',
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
                  label: group.isCompleted ? 'Selesai' : 'Catat Setoran +1',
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
                              'Setoran ${group.name} tercatat!',
                            );
                          }
                        },
                ),
              ),
              const SizedBox(width: 8),
              MihuuIconButton(
                icon: LucideIcons.trash2,
                tooltip: 'Hapus grup',
                size: 38,
                iconSize: 17,
                color: ds.expenseColor,
                onPressed: () async {
                  final ok = await showMihuuConfirmDialog(
                    context,
                    title: 'Hapus "${group.name}"?',
                    message: 'Catatan progres arisan ini akan dihapus.',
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
