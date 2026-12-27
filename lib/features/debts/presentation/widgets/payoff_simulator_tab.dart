import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/entities/payoff_simulation.dart';
import '../../domain/usecases/calculate_installment_schedule.dart';
import '../providers/debt_providers.dart';
import 'debt_form_sheet.dart';
import 'debt_guide_sheets.dart';

enum _SimulatorMode { calculator, strategy }

class PayoffSimulatorTab extends ConsumerStatefulWidget {
  const PayoffSimulatorTab({super.key, this.onAddDebt});

  final VoidCallback? onAddDebt;

  @override
  ConsumerState<PayoffSimulatorTab> createState() => _PayoffSimulatorTabState();
}

class _PayoffSimulatorTabState extends ConsumerState<PayoffSimulatorTab> {
  _SimulatorMode _mode = _SimulatorMode.strategy;

  late final TextEditingController _extraController;
  final _principalController = TextEditingController(text: '700000');
  final _tenureController = TextEditingController(text: '6');
  final _upfrontFeeController = TextEditingController();
  final _feeOrRateController = TextEditingController(text: '75599');
  InstallmentInterestMode _interestMode = InstallmentInterestMode.flatFee;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(extraMonthlyPaymentProvider);
    _extraController = TextEditingController(
      text: initial > 0 ? initial.toString() : '',
    );
  }

  @override
  void dispose() {
    _extraController.dispose();
    _principalController.dispose();
    _tenureController.dispose();
    _upfrontFeeController.dispose();
    _feeOrRateController.dispose();
    super.dispose();
  }

  int _parseInt(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  int _parseInterestBps(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 0;
    final parts = normalized.split('.');
    final whole = int.tryParse(parts[0]) ?? 0;
    int frac = 0;
    if (parts.length > 1) {
      final padded = '${parts[1]}00'.substring(0, 2);
      frac = int.tryParse(padded) ?? 0;
    }
    return whole * 100 + frac;
  }

  void _onExtraChanged(String raw) {
    ref.read(extraMonthlyPaymentProvider.notifier).setAmount(_parseInt(raw));
  }

  void _applyPreset(int amount) {
    _extraController.text = amount.toString();
    ref.read(extraMonthlyPaymentProvider.notifier).setAmount(amount);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 40),
      children: [
        Row(
          children: [
            Expanded(
              child: MihuuChip(
                label: 'Strategi Lunas',
                icon: LucideIcons.trendingDown,
                selected: _mode == _SimulatorMode.strategy,
                onTap: () => setState(() => _mode = _SimulatorMode.strategy),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MihuuChip(
                label: 'Hitung Cicilan',
                icon: LucideIcons.calculator,
                selected: _mode == _SimulatorMode.calculator,
                onTap: () => setState(() => _mode = _SimulatorMode.calculator),
              ),
            ),
            const DebtInfoIconButton(
              title: 'Snowball vs Avalanche',
              description:
                  'Snowball melunasi utang bernominal terkecil dulu biar cepat selesai dan termotivasi. Avalanche melunasi bunga tertinggi dulu biar total bunga paling hemat.',
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_mode == _SimulatorMode.calculator)
          _buildCalculator(cs, ds)
        else
          _buildStrategyComparison(cs, ds),
      ],
    );
  }

  Widget _buildCalculator(ColorScheme cs, MihuuDesignSystem ds) {
    final principal = _parseInt(_principalController.text);
    final tenureRaw = _parseInt(_tenureController.text);
    final tenure = tenureRaw <= 0 ? 1 : tenureRaw;
    final upfrontFee = _parseInt(_upfrontFeeController.text);
    final isFlat = _interestMode == InstallmentInterestMode.flatFee;
    final flatFee = isFlat ? _parseInt(_feeOrRateController.text) : 0;
    final rateBps = isFlat ? 0 : _parseInterestBps(_feeOrRateController.text);

    final result = const CalculateInstallmentSchedule().calculate(
      principalAmount: principal,
      tenureMonths: tenure,
      upfrontFee: upfrontFee,
      flatFee: flatFee,
      annualRateBps: rateBps,
      mode: _interestMode,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(ds.cardRadius),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.72),
              width: ds.borderWidth,
            ),
            boxShadow: ds.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MihuuTextField(
                controller: _principalController,
                label: 'Pokok pinjaman (Rp)',
                hint: 'Contoh 700000',
                prefixIcon: LucideIcons.wallet,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: MihuuTextField(
                      controller: _tenureController,
                      label: 'Tenor (bulan)',
                      hint: '6',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MihuuTextField(
                      controller: _upfrontFeeController,
                      label: 'Biaya admin (Rp)',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in [3, 6, 12, 24])
                    MihuuChip(
                      label: '$m bln',
                      selected: tenureRaw == m,
                      onTap: () {
                        setState(() => _tenureController.text = m.toString());
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: MihuuChip(
                      label: 'Biaya Flat (Rp)',
                      selected: isFlat,
                      onTap: () {
                        setState(() {
                          _interestMode = InstallmentInterestMode.flatFee;
                          _feeOrRateController.clear();
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MihuuChip(
                      label: 'Bunga/thn (%)',
                      selected: !isFlat,
                      onTap: () {
                        setState(() {
                          _interestMode = InstallmentInterestMode.annualRateBps;
                          _feeOrRateController.clear();
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              MihuuTextField(
                controller: _feeOrRateController,
                label: isFlat
                    ? 'Total biaya cicilan / bunga flat (Rp)'
                    : 'Suku bunga per tahun (%)',
                hint: isFlat ? 'Contoh 75599' : 'Contoh 12',
                keyboardType: isFlat
                    ? TextInputType.number
                    : const TextInputType.numberWithOptions(decimal: true),
                inputFormatters:
                    isFlat ? [FilteringTextInputFormatter.digitsOnly] : null,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(ds.cardRadius),
            border: Border.all(color: cs.primary, width: 1.5),
            boxShadow: ds.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimasi Cicilan per Bulan',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                CurrencyFormatter.format(result.monthlyAmount),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: 'Total Bayar',
                      value: CurrencyFormatter.format(result.totalPayable),
                    ),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'Total Bunga & Biaya',
                      value: CurrencyFormatter.format(
                        result.upfrontFee + result.totalInterestOrFee,
                      ),
                    ),
                  ),
                ],
              ),
              if (result.items.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Rincian Cicilan Bulanan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ...result.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${item.index}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Bulan ${item.index}/${item.totalCount}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(item.amount),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (principal > 0) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: MihuuButton(
                    label: 'Simpan sebagai Utang',
                    icon: LucideIcons.plus,
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => DebtFormSheet(
                          initialType: DebtType.debt,
                          prefillPrincipal: principal,
                          prefillTenureMonths: tenure,
                          prefillUpfrontFee: upfrontFee,
                          prefillFlatFee: isFlat ? flatFee : 0,
                          prefillInterestRateBps: isFlat ? 0 : rateBps,
                          prefillInterestMode: isFlat
                              ? (flatFee > 0
                                  ? DebtInterestMode.flatNominal
                                  : DebtInterestMode.none)
                              : (rateBps > 0
                                  ? DebtInterestMode.percentAnnual
                                  : DebtInterestMode.none),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStrategyComparison(ColorScheme cs, MihuuDesignSystem ds) {
    final debts = ref.watch(debtsStreamProvider).value ?? const [];
    final paylaterSummaries = ref.watch(paylaterAccountSummariesProvider);
    final includePaylater = ref.watch(includePaylaterInSimulatorProvider);
    final activeDebts = debts
        .where((d) =>
            d.type == DebtType.debt && !d.isSettled && d.remainingAmount > 0)
        .toList();
    final activePaylaterCount =
        paylaterSummaries.where((s) => s.totalUnpaidBill > 0).length;
    final hasAnyActive =
        activeDebts.isNotEmpty || (includePaylater && activePaylaterCount > 0);

    if (!hasAnyActive) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(ds.cardRadius),
              ),
              child: Icon(
                LucideIcons.sparkles,
                size: 28,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada utang aktif',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tab Simulator membandingkan strategi Snowball dan Avalanche untuk melihat cara tercepat dan paling hemat melunasi utangmu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(ds.buttonRadius),
              ),
              child: Text(
                'Contoh: Punya 2 cicilan aktif (Rp500rb & Rp2jt), lalu ingin tahu mana yang sebaiknya dilunasi lebih dulu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
            if (activePaylaterCount > 0) ...[
              const SizedBox(height: 16),
              MihuuChip(
                label: 'Sertakan PayLater ($activePaylaterCount)',
                icon: LucideIcons.creditCard,
                selected: includePaylater,
                onTap: () => ref
                    .read(includePaylaterInSimulatorProvider.notifier)
                    .toggle(),
              ),
            ],
            if (widget.onAddDebt != null) ...[
              const SizedBox(height: 12),
              MihuuButton(
                label: 'Catat Utang Pertama',
                icon: LucideIcons.plus,
                variant: MihuuButtonVariant.soft,
                onPressed: widget.onAddDebt,
              ),
            ],
          ],
        ),
      );
    }

    final extraAmount = ref.watch(extraMonthlyPaymentProvider);
    final comparison = ref.watch(payoffComparisonProvider);
    final saved = comparison.interestSaved;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(ds.cardRadius),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.72),
              width: ds.borderWidth,
            ),
            boxShadow: ds.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MihuuTextField(
                controller: _extraController,
                label: 'Dana tambahan per bulan (Rp)',
                hint: 'Contoh 500000',
                prefixIcon: LucideIcons.wallet,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _onExtraChanged,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in [100000, 250000, 500000, 1000000])
                    MihuuChip(
                      label: '+${CurrencyFormatter.format(preset)}',
                      selected: extraAmount == preset,
                      onTap: () => _applyPreset(preset),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Ditambahkan di luar total cicilan minimum setiap bulan.',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
              if (activePaylaterCount > 0) ...[
                const SizedBox(height: 12),
                MihuuChip(
                  label: 'Sertakan PayLater ($activePaylaterCount)',
                  icon: LucideIcons.creditCard,
                  selected: includePaylater,
                  onTap: () => ref
                      .read(includePaylaterInSimulatorProvider.notifier)
                      .toggle(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (saved > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ds.incomeSurface,
              borderRadius: BorderRadius.circular(ds.cardRadius),
              border: Border.all(
                color: ds.incomeColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.badgeCheck,
                  color: ds.incomeColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Avalanche lebih hemat bunga ${CurrencyFormatter.format(saved)} dibanding Snowball.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ds.incomeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        _StrategyCard(
          title: 'Debt Snowball',
          subtitle: 'Lunasi nominal terkecil dulu biar cepat lega',
          icon: LucideIcons.snowflake,
          plan: comparison.snowball,
          isRecommended:
              comparison.recommendedStrategy == PayoffStrategy.snowball,
        ),
        const SizedBox(height: 12),
        _StrategyCard(
          title: 'Debt Avalanche',
          subtitle: 'Lunasi bunga tertinggi dulu biar paling hemat',
          icon: LucideIcons.trendingDown,
          plan: comparison.avalanche,
          isRecommended:
              comparison.recommendedStrategy == PayoffStrategy.avalanche,
        ),
      ],
    );
  }
}

class _StrategyCard extends StatelessWidget {
  const _StrategyCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.plan,
    required this.isRecommended,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final PayoffPlanResult plan;
  final bool isRecommended;

  String _formatDuration(int months) {
    if (!plan.isCompleted) return 'Lebih dari 50 tahun';
    if (months <= 0) return 'Lunas';
    final years = months ~/ 12;
    final rem = months % 12;
    if (years == 0) return '$rem bulan';
    if (rem == 0) return '$years tahun';
    return '$years thn $rem bln';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: BorderRadius.circular(ds.cardRadius),
        border: Border.all(
          color: isRecommended
              ? cs.primary
              : ds.cardBorder.withValues(alpha: 0.72),
          width: isRecommended ? 1.6 : ds.borderWidth,
        ),
        boxShadow: ds.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: cs.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isRecommended)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Disarankan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Estimasi Lunas',
                    value: _formatDuration(plan.monthsToPayoff),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Total Bunga',
                    value: CurrencyFormatter.format(plan.totalInterestPaid),
                  ),
                ),
              ],
            ),
          ),
          if (plan.steps.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Urutan Pelunasan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...plan.steps.asMap().entries.map((entry) {
              final idx = entry.key + 1;
              final step = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$idx',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              step.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          if (step.isPaylater) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest
                                    .withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'PayLater',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      'Bln ke-${step.payoffMonth}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }
}
