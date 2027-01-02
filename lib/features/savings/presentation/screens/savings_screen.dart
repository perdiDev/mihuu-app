import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/detent_budget_slider.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/pastel_confetti_overlay.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../../core/widgets/searchable_icon_picker.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/savings_goal_entity.dart';
import '../../domain/repositories/savings_repository.dart';
import '../providers/savings_providers.dart';
import '../widgets/savings_icon_helper.dart';

class SavingsScreen extends ConsumerStatefulWidget {
  const SavingsScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  @override
  ConsumerState<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends ConsumerState<SavingsScreen> {
  int _confettiCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;
      ref.read(soundEffectsServiceProvider).playSoftMeow(enabled: soundEnabled);
    });
  }

  void _celebrate() {
    if (!mounted) return;
    setState(() => _confettiCount++);
    final profile = ref.read(userProfileProvider);
    final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;
    ref
        .read(soundEffectsServiceProvider)
        .playGoalCelebration(enabled: soundEnabled);
    final isEn = profile.language == AppLanguage.en;
    showMihuuToast(
      context,
      isEn
          ? 'Yay! Savings goal reached!'
          : 'Yeay! Target tabungan tercapai!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final goalsAsync = ref.watch(savingsGoalsProvider);
    final theme = Theme.of(context);

    final fabBottom = widget.isShellTab
        ? MihuuBottomNav.visualHeight + MediaQuery.viewPaddingOf(context).bottom + 4
        : 12.0;

    return PastelConfettiOverlay(
      triggerCount: _confettiCount,
      child: MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(right: 4, bottom: fabBottom),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Savings Goal' : 'Tambah Celengan',
          onPressed: () => _showGoalForm(context, ref),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Savings Goals' : 'Celengan Target',
            subtitle: isEn
                ? 'Set aside little by little to reach your dreams'
                : 'Sisihkan pelan-pelan biar impian cepat tercapai',
            showBack: !widget.isShellTab,
            trailing: MihuuIconButton(
              icon: LucideIcons.heart,
              tooltip: isEn ? 'Date Jar' : 'Tabungan Kencan',
              size: 40,
              iconSize: 18,
              color: const Color(0xFFD96C8C),
              onPressed: () => context.push('/date-jar'),
            ),
          ),
          Expanded(
            child: goalsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load savings goals. Please try again later.'
                      : 'Celengan belum bisa dimuat. Coba lagi nanti ya.',
                ),
              ),
              data: (goals) {
                if (goals.isEmpty) {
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
                              LucideIcons.coins,
                              size: 30,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isEn ? 'No savings goals yet' : 'Belum ada celengan',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Create your first goal like Vacation, Skincare, or Concert!'
                                : 'Yuk buat target pertama seperti Liburan, Skincare, atau Konser!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          MihuuButton(
                            label: isEn ? 'Create Goal' : 'Buat Celengan',
                            icon: LucideIcons.plus,
                            onPressed: () => _showGoalForm(context, ref),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final totalSaved =
                    goals.fold<int>(0, (sum, g) => sum + g.currentAmount);
                final totalTarget =
                    goals.fold<int>(0, (sum, g) => sum + g.targetAmount);
                final overallPct = totalTarget <= 0
                    ? 0
                    : ((totalSaved * 100 + totalTarget ~/ 2) ~/ totalTarget)
                        .clamp(0, 100);

                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    widget.isShellTab ? fabBottom + 76 : 96,
                  ),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Total saved' : 'Total terkumpul',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: SafeCurrencyText(
                                  CurrencyFormatter.format(totalSaved),
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              Text(
                                '$overallPct%',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isEn
                                ? 'of ${CurrencyFormatter.format(totalTarget)} target'
                                : 'dari target ${CurrencyFormatter.format(totalTarget)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...goals.map(
                      (goal) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SavingsGoalCard(
                          goal: goal,
                          isEn: isEn,
                          onDeposit: () =>
                              _showAdjustSheet(context, ref, goal, isAdd: true),
                          onWithdraw: () => _showAdjustSheet(
                            context,
                            ref,
                            goal,
                            isAdd: false,
                          ),
                          onEdit: () => _showGoalForm(context, ref, existing: goal),
                          onHistory: () => _showHistorySheet(context, goal),
                          onDelete: () =>
                              _confirmDelete(context, ref, goal, isEn: isEn),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalEntity goal, {
    required bool isEn,
  }) async {
    final ok = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'Delete savings goal?' : 'Hapus celengan?',
      message: goal.currentAmount > 0
          ? (isEn
              ? 'Goal "${goal.name}" still has ${CurrencyFormatter.format(goal.currentAmount)}. Deleting it removes its history without changing wallet balances.'
              : 'Celengan "${goal.name}" masih berisi ${CurrencyFormatter.format(goal.currentAmount)}. Menghapusnya akan menghapus riwayat celengan tanpa mengubah saldo dompet.')
          : (isEn
              ? 'Goal "${goal.name}" will be permanently deleted.'
              : 'Target "${goal.name}" akan dihapus permanen.'),
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(savingsRepositoryProvider).deleteGoal(goal.id);
      if (context.mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Goal "${goal.name}" deleted.'
              : 'Celengan "${goal.name}" dihapus.',
        );
      }
    } on SavingsFailure catch (e) {
      if (context.mounted) {
        showMihuuToast(context, e.message);
      }
    } on Exception catch (_) {
      if (context.mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Failed to delete savings goal.'
              : 'Gagal menghapus celengan.',
        );
      }
    }
  }

  Future<void> _showHistorySheet(
    BuildContext context,
    SavingsGoalEntity goal,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SavingsHistorySheet(goal: goal),
    );
  }

  Future<void> _showGoalForm(
    BuildContext context,
    WidgetRef ref, {
    SavingsGoalEntity? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SavingsGoalFormSheet(existing: existing),
    );
  }

  Future<void> _showAdjustSheet(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalEntity goal, {
    required bool isAdd,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdjustSavingsSheet(
        goal: goal,
        isAdd: isAdd,
        onCompleted: _celebrate,
      ),
    );
  }
}

class _SavingsGoalCard extends StatelessWidget {
  const _SavingsGoalCard({
    required this.goal,
    required this.isEn,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onEdit,
    required this.onHistory,
    required this.onDelete,
  });

  final SavingsGoalEntity goal;
  final bool isEn;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;
  final VoidCallback onEdit;
  final VoidCallback onHistory;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final color = Color(goal.colorHex);
    final pct = goal.progressPercent;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  savingsIconFromKey(goal.iconKey),
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            goal.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (goal.isCompleted) ...[
                          const SizedBox(width: 6),
                          Icon(
                            LucideIcons.circleCheck,
                            size: 16,
                            color: ds.incomeColor,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${CurrencyFormatter.format(goal.currentAmount)} / ${CurrencyFormatter.format(goal.targetAmount)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: color.withValues(alpha: 0.14)),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: pct / 100.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (goal.targetDate != null && !goal.isCompleted) ...[
            Builder(
              builder: (context) {
                final days = goal.daysRemaining();
                final daily = goal.dailyTargetAmount();
                final weekly = goal.weeklyTargetAmount();
                if (days == null) return const SizedBox.shrink();
                final countdownText = days < 0
                    ? (isEn
                        ? 'Overdue by ${days.abs()} days'
                        : 'Jatuh tempo lewat ${days.abs()} hari')
                    : days == 0
                        ? (isEn ? 'Due today' : 'Jatuh tempo hari ini')
                        : (isEn ? '$days days left' : '$days hari lagi');
                final suggestion = daily != null && weekly != null
                    ? (isEn
                        ? ' • ${CurrencyFormatter.format(daily)}/d or ${CurrencyFormatter.format(weekly)}/wk'
                        : ' • ${CurrencyFormatter.format(daily)}/hr atau ${CurrencyFormatter.format(weekly)}/mgg')
                    : '';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.calendarClock,
                          size: 14,
                          color: color,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '$countdownText$suggestion',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  goal.isCompleted
                      ? (isEn
                          ? 'Yay, goal reached!'
                          : 'Yeay, target tercapai!')
                      : (isEn
                          ? '${CurrencyFormatter.format(goal.remainingAmount)} left'
                          : 'Kurang ${CurrencyFormatter.format(goal.remainingAmount)}'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: goal.isCompleted
                        ? ds.incomeColor
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.history,
                size: 34,
                iconSize: 15,
                tooltip: isEn ? 'History' : 'Riwayat',
                onPressed: onHistory,
              ),
              const SizedBox(width: 6),
              MihuuIconButton(
                icon: LucideIcons.pencil,
                size: 34,
                iconSize: 15,
                tooltip: isEn ? 'Edit' : 'Edit',
                onPressed: onEdit,
              ),
              const SizedBox(width: 6),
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MihuuButton(
                  label: isEn ? 'Deposit' : 'Sisihkan',
                  icon: LucideIcons.plus,
                  height: 40,
                  onPressed: onDeposit,
                ),
              ),
              if (goal.currentAmount > 0) ...[
                const SizedBox(width: 8),
                MihuuButton(
                  label: isEn ? 'Withdraw' : 'Tarik',
                  variant: MihuuButtonVariant.secondary,
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onPressed: onWithdraw,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SavingsGoalFormSheet extends ConsumerStatefulWidget {
  const _SavingsGoalFormSheet({this.existing});
  final SavingsGoalEntity? existing;

  @override
  ConsumerState<_SavingsGoalFormSheet> createState() =>
      _SavingsGoalFormSheetState();
}

class _SavingsGoalFormSheetState extends ConsumerState<_SavingsGoalFormSheet> {
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _initialCtrl = TextEditingController();
  late String _iconKey;
  late int _colorHex;
  int? _defaultCardId;
  DateTime? _targetDate;
  String? _error;
  bool _saving = false;

  static final _dateFmt = DateFormat('d MMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl.text = e?.name ?? '';
    _targetCtrl.text = e?.targetAmount.toString() ?? '';
    _initialCtrl.text = e?.currentAmount.toString() ?? '0';
    _iconKey = e?.iconKey ?? 'piggy_bank';
    _colorHex = e?.colorHex ?? savingsColorChoices.first;
    _defaultCardId = e?.defaultCardId;
    _targetDate = e?.targetDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    _initialCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final target = int.tryParse(_targetCtrl.text.replaceAll(RegExp(r'\D'), ''));
    final initial =
        int.tryParse(_initialCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    if (target == null || target <= 0) {
      setState(() => _error = 'Target nominal harus lebih dari Rp0 ya.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(savingsRepositoryProvider).saveGoal(
            id: widget.existing?.id,
            name: _nameCtrl.text,
            targetAmount: target,
            currentAmount: initial,
            iconKey: _iconKey,
            colorHex: _colorHex,
            defaultCardId: _defaultCardId,
            targetDate: _targetDate,
          );
      if (mounted) Navigator.of(context).pop();
    } on SavingsFailure catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final activeDateFmt = isEn ? DateFormat('d MMM yyyy', 'en_US') : _dateFmt;
    final theme = Theme.of(context);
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.existing == null
                        ? (isEn ? 'Create Savings Goal' : 'Buat Celengan')
                        : (isEn ? 'Edit Savings Goal' : 'Edit Celengan'),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  size: 34,
                  iconSize: 16,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MihuuTextField(
              controller: _nameCtrl,
              label: isEn ? 'Goal name' : 'Nama target',
              hint: isEn
                  ? 'e.g. Bali Trip, Concert'
                  : 'Mis. Liburan ke Bali, Konser',
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _targetCtrl,
              label: isEn ? 'Target amount (Rp)' : 'Target nominal (Rp)',
              hint: isEn ? 'e.g. 2000000' : 'Mis. 2000000',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 6),
            DetentBudgetSlider(
              value: int.tryParse(
                    _targetCtrl.text.replaceAll(RegExp(r'\D'), ''),
                  ) ??
                  1000000,
              min: 100000,
              max: 10000000,
              step: 100000,
              onChanged: (snapped) => setState(() {
                _targetCtrl.text = snapped.toString();
                _error = null;
              }),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _initialCtrl,
              label: isEn ? 'Starting balance (Rp)' : 'Saldo awal (Rp)',
              hint: '0',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 14),
            Text(
              isEn
                  ? 'Sinking Fund Due Date (optional)'
                  : 'Jatuh Tempo Sinking Fund (opsional)',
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
                  label: _targetDate == null
                      ? (isEn ? 'Pick date' : 'Pilih tanggal')
                      : activeDateFmt.format(_targetDate!),
                  icon: LucideIcons.calendar,
                  selected: _targetDate != null,
                  onTap: () async {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final initialDate =
                        _targetDate ?? today.add(const Duration(days: 90));
                    final firstDate =
                        initialDate.isBefore(today) ? initialDate : today;
                    final lastYear = initialDate.year > today.year + 10
                        ? initialDate.year
                        : today.year + 10;
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: initialDate,
                      firstDate: firstDate,
                      lastDate: DateTime(lastYear, 12, 31),
                      helpText:
                          isEn ? 'Select target date' : 'Pilih target tanggal',
                    );
                    if (picked != null && mounted) {
                      setState(() => _targetDate = picked);
                    }
                  },
                ),
                MihuuChip(
                  label: isEn ? '+1 mo' : '+1 bln',
                  selected: false,
                  onTap: () => setState(
                    () => _targetDate = DateTime.now().add(const Duration(days: 30)),
                  ),
                ),
                MihuuChip(
                  label: isEn ? '+3 mo' : '+3 bln',
                  selected: false,
                  onTap: () => setState(
                    () => _targetDate = DateTime.now().add(const Duration(days: 90)),
                  ),
                ),
                MihuuChip(
                  label: isEn ? '+6 mo' : '+6 bln',
                  selected: false,
                  onTap: () => setState(
                    () => _targetDate = DateTime.now().add(const Duration(days: 180)),
                  ),
                ),
                if (_targetDate != null)
                  MihuuChip(
                    label: isEn ? 'Clear' : 'Hapus',
                    icon: LucideIcons.x,
                    selected: false,
                    onTap: () => setState(() => _targetDate = null),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Builder(
              builder: (context) {
                final summaries =
                    ref.watch(cardBalanceSummariesProvider).value ?? const [];
                final wallets =
                    summaries.where((s) => !s.card.isPaylater).toList();
                if (wallets.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Default wallet (optional)' : 'Dompet utama (opsional)',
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
                        ...wallets.map((w) {
                          return MihuuChip(
                            label: w.card.name,
                            icon: LucideIcons.wallet,
                            selected: _defaultCardId == w.card.id,
                            onTap: () =>
                                setState(() => _defaultCardId = w.card.id),
                          );
                        }),
                        MihuuChip(
                          label: isEn ? 'None' : 'Tidak ada',
                          selected: _defaultCardId == null,
                          onTap: () => setState(() => _defaultCardId = null),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                );
              },
            ),
            Text(
              isEn ? 'Icon' : 'Ikon',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SearchableIconPicker(
              choices: savingsIconChoices,
              selectedKey: _iconKey,
              onSelected: (key) => setState(() => _iconKey = key),
              iconBuilder: savingsIconFromKey,
            ),
            const SizedBox(height: 14),
            Text(
              isEn ? 'Color' : 'Warna',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: savingsColorChoices.map((hex) {
                final selected = hex == _colorHex;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _colorHex = hex),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: selected
                          ? const Icon(
                              LucideIcons.check,
                              color: Colors.white,
                              size: 16,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 18),
            MihuuButton(
              label: isEn ? 'Save Goal' : 'Simpan Celengan',
              icon: LucideIcons.check,
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdjustSavingsSheet extends ConsumerStatefulWidget {
  const _AdjustSavingsSheet({
    required this.goal,
    required this.isAdd,
    this.onCompleted,
  });
  final SavingsGoalEntity goal;
  final bool isAdd;
  final VoidCallback? onCompleted;

  @override
  ConsumerState<_AdjustSavingsSheet> createState() =>
      _AdjustSavingsSheetState();
}

class _AdjustSavingsSheetState extends ConsumerState<_AdjustSavingsSheet> {
  final _amountCtrl = TextEditingController();
  int? _selectedCardId;
  bool _initializedCard = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  int get _parsedAmount =>
      int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  Future<void> _submit({
    required bool isEn,
    required String? selectedWalletName,
    required int? selectedWalletBalance,
  }) async {
    final amount = _parsedAmount;
    if (amount <= 0) {
      setState(
        () => _error = isEn
            ? 'Enter an amount greater than Rp0.'
            : 'Masukkan nominal lebih dari Rp0 ya.',
      );
      return;
    }
    if (!widget.isAdd && amount > widget.goal.currentAmount) {
      setState(
        () => _error = isEn
            ? 'Amount exceeds goal balance (${CurrencyFormatter.format(widget.goal.currentAmount)}).'
            : 'Nominal melebihi saldo celengan (${CurrencyFormatter.format(widget.goal.currentAmount)}).',
      );
      return;
    }
    if (widget.isAdd &&
        _selectedCardId != null &&
        selectedWalletBalance != null &&
        amount > selectedWalletBalance) {
      setState(
        () => _error = isEn
            ? 'Insufficient balance in ${selectedWalletName ?? 'selected wallet'}.'
            : 'Saldo ${selectedWalletName ?? 'dompet'} tidak cukup untuk nominal ini.',
      );
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final wasCompleted = widget.goal.isCompleted;
      final updated = await ref.read(savingsRepositoryProvider).adjustAmount(
            id: widget.goal.id,
            deltaAmount: widget.isAdd ? amount : -amount,
            cardId: _selectedCardId,
          );
      final nowCompleted = widget.isAdd && (updated?.isCompleted ?? false);
      HapticFeedback.lightImpact();
      if (mounted) {
        final formatted = CurrencyFormatter.format(amount);
        final toastMsg = widget.isAdd
            ? (selectedWalletName != null
                ? (isEn
                    ? 'Saved $formatted from $selectedWalletName.'
                    : '$formatted disisihkan dari $selectedWalletName.')
                : (isEn ? 'Saved $formatted.' : '$formatted ditambahkan.'))
            : (selectedWalletName != null
                ? (isEn
                    ? 'Withdrew $formatted to $selectedWalletName.'
                    : '$formatted ditarik ke $selectedWalletName.')
                : (isEn ? 'Withdrew $formatted.' : '$formatted ditarik.'));
        Navigator.of(context).pop();
        if (!wasCompleted && nowCompleted) {
          widget.onCompleted?.call();
        } else {
          showMihuuToast(context, toastMsg);
        }
      }
    } on SavingsFailure catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    const quickAmounts = [20000, 50000, 100000, 250000];

    final summaries = ref.watch(cardBalanceSummariesProvider).value ?? const [];
    final wallets = summaries.where((s) => !s.card.isPaylater).toList();

    if (!_initializedCard && wallets.isNotEmpty) {
      _initializedCard = true;
      final preferredId = widget.goal.defaultCardId;
      final hasPreferred =
          preferredId != null && wallets.any((w) => w.card.id == preferredId);
      _selectedCardId = hasPreferred ? preferredId : wallets.first.card.id;
    }

    final selectedSummary = _selectedCardId == null
        ? null
        : wallets.where((w) => w.card.id == _selectedCardId).firstOrNull;
    final parsed = _parsedAmount;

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isAdd
                        ? (isEn
                            ? 'Deposit to "${widget.goal.name}"'
                            : 'Sisihkan ke "${widget.goal.name}"')
                        : (isEn
                            ? 'Withdraw from "${widget.goal.name}"'
                            : 'Tarik dari "${widget.goal.name}"'),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  size: 34,
                  iconSize: 16,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.isAdd
                  ? (isEn
                      ? 'Current: ${CurrencyFormatter.format(widget.goal.currentAmount)} • Remaining: ${CurrencyFormatter.format(widget.goal.remainingAmount)}'
                      : 'Terkumpul: ${CurrencyFormatter.format(widget.goal.currentAmount)} • Kurang: ${CurrencyFormatter.format(widget.goal.remainingAmount)}')
                  : (isEn
                      ? 'Available in goal: ${CurrencyFormatter.format(widget.goal.currentAmount)}'
                      : 'Tersedia di celengan: ${CurrencyFormatter.format(widget.goal.currentAmount)}'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 14),
            MihuuTextField(
              controller: _amountCtrl,
              label: isEn ? 'Amount (Rp)' : 'Nominal (Rp)',
              hint: isEn ? 'e.g. 50000' : 'Mis. 50000',
              textCapitalization: TextCapitalization.none,
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...quickAmounts.map((val) {
                  return MihuuChip(
                    label: CurrencyFormatter.format(val),
                    selected: _amountCtrl.text == val.toString(),
                    onTap: () => setState(() {
                      _amountCtrl.text = val.toString();
                      _error = null;
                    }),
                  );
                }),
                if (!widget.isAdd && widget.goal.currentAmount > 0)
                  MihuuChip(
                    label: isEn ? 'Withdraw all' : 'Tarik semua',
                    selected:
                        _amountCtrl.text == widget.goal.currentAmount.toString(),
                    onTap: () => setState(() {
                      _amountCtrl.text = widget.goal.currentAmount.toString();
                      _error = null;
                    }),
                  ),
              ],
            ),
            if (wallets.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                widget.isAdd
                    ? (isEn ? 'Source wallet' : 'Sumber dompet')
                    : (isEn ? 'Destination wallet' : 'Dompet tujuan'),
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
                  ...wallets.map((w) {
                    final isSelected = _selectedCardId == w.card.id;
                    return MihuuChip(
                      label:
                          '${w.card.name} (${CurrencyFormatter.format(w.currentBalance)})',
                      icon: LucideIcons.wallet,
                      selected: isSelected,
                      onTap: () => setState(() {
                        _selectedCardId = w.card.id;
                        _error = null;
                      }),
                    );
                  }),
                  MihuuChip(
                    label: isEn ? 'No wallet' : 'Tanpa dompet',
                    selected: _selectedCardId == null,
                    onTap: () => setState(() {
                      _selectedCardId = null;
                      _error = null;
                    }),
                  ),
                ],
              ),
              if (selectedSummary != null && parsed > 0) ...[
                const SizedBox(height: 8),
                Text(
                  widget.isAdd
                      ? (isEn
                          ? 'Wallet balance after: ${CurrencyFormatter.format(selectedSummary.currentBalance - parsed)}'
                          : 'Saldo dompet setelahnya: ${CurrencyFormatter.format(selectedSummary.currentBalance - parsed)}')
                      : (isEn
                          ? 'Wallet balance after: ${CurrencyFormatter.format(selectedSummary.currentBalance + parsed)}'
                          : 'Saldo dompet setelahnya: ${CurrencyFormatter.format(selectedSummary.currentBalance + parsed)}'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: widget.isAdd && parsed > selectedSummary.currentBalance
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            MihuuButton(
              label: widget.isAdd
                  ? (isEn ? 'Save Deposit' : 'Simpan Tabungan')
                  : (isEn ? 'Withdraw Funds' : 'Tarik Dana'),
              expand: true,
              onPressed: _saving
                  ? null
                  : () => _submit(
                        isEn: isEn,
                        selectedWalletName: selectedSummary?.card.name,
                        selectedWalletBalance: selectedSummary?.currentBalance,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingsHistorySheet extends ConsumerWidget {
  const _SavingsHistorySheet({required this.goal});
  final SavingsGoalEntity goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final entriesAsync = ref.watch(savingsEntriesProvider(goal.id));
    final summaries = ref.watch(cardBalanceSummariesProvider).value ?? const [];
    final walletNames = {
      for (final s in summaries) s.card.id: s.card.name,
    };
    final dateFmt = isEn
        ? DateFormat('d MMM yyyy, HH:mm', 'en_US')
        : DateFormat('d MMM yyyy, HH:mm', 'id_ID');

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        20 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isEn
                      ? 'History — ${goal.name}'
                      : 'Riwayat — ${goal.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.x,
                size: 34,
                iconSize: 16,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Flexible(
            child: entriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  isEn
                      ? 'Failed to load history.'
                      : 'Gagal memuat riwayat celengan.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
              data: (entries) {
                if (entries.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      isEn
                          ? 'No deposits or withdrawals recorded yet.'
                          : 'Belum ada riwayat setor atau tarik.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final e = entries[index];
                    final isDeposit = e.isDeposit;
                    final walletName =
                        e.cardId != null ? walletNames[e.cardId!] : null;
                    final accent =
                        isDeposit ? ds.incomeColor : ds.expenseColor;
                    return MihuuSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isDeposit
                                ? LucideIcons.arrowDownLeft
                                : LucideIcons.arrowUpRight,
                            size: 18,
                            color: accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isDeposit
                                      ? (isEn ? 'Deposit' : 'Setor')
                                      : (isEn ? 'Withdraw' : 'Tarik'),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  [
                                    dateFmt.format(e.occurredAt.toLocal()),
                                    ?walletName,
                                  ].join(' • '),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${isDeposit ? '+' : '-'}${CurrencyFormatter.format(e.amount)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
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
