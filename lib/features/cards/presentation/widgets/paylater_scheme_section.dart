import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/entities/paylater_entities.dart';
import '../../domain/usecases/paylater_billing_calculator.dart';

class PaylaterSchemeSection extends StatelessWidget {
  const PaylaterSchemeSection({
    super.key,
    required this.card,
    required this.occurredAt,
    required this.principalAmount,
    required this.scheme,
    required this.tenureController,
    required this.feeController,
    required this.feeMode,
    required this.onSchemeChanged,
    required this.onTenureQuickTap,
    required this.onFeeModeChanged,
    required this.onChanged,
  });

  final CardEntity card;
  final DateTime occurredAt;
  final int principalAmount;
  final PaylaterPaymentScheme scheme;
  final TextEditingController tenureController;
  final TextEditingController feeController;
  final PaylaterFeeMode feeMode;
  final ValueChanged<PaylaterPaymentScheme> onSchemeChanged;
  final ValueChanged<int> onTenureQuickTap;
  final ValueChanged<PaylaterFeeMode> onFeeModeChanged;
  final VoidCallback onChanged;

  static int parseTenure(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null || parsed < 1) return 1;
    return parsed > 60 ? 60 : parsed;
  }

  static int parseFeeRaw(String raw, PaylaterFeeMode mode) {
    if (mode == PaylaterFeeMode.flat) {
      final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.isEmpty) return 0;
      return int.tryParse(digits) ?? 0;
    }
    // Parse decimal percentage into hundredths (e.g. 2.5 -> 250) without float currency math.
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 0;
    final parts = normalized.split('.');
    final whole = int.tryParse(parts[0].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    var frac = 0;
    if (parts.length > 1) {
      final fracStr =
          parts[1].replaceAll(RegExp(r'[^0-9]'), '').padRight(2, '0');
      frac = int.tryParse(fracStr.substring(0, 2)) ?? 0;
    }
    return whole * 100 + frac;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);
    final billingDay = (card.billingDay ?? 1).clamp(1, 31);
    final tenure = scheme == PaylaterPaymentScheme.installment
        ? parseTenure(tenureController.text)
        : 1;
    final feeValue = scheme == PaylaterPaymentScheme.installment
        ? parseFeeRaw(feeController.text, feeMode)
        : 0;
    final totalFee = scheme == PaylaterPaymentScheme.installment
        ? PaylaterBillingCalculator.computeInstallmentFee(
            principalAmount: principalAmount > 0 ? principalAmount : 0,
            feeMode: feeMode,
            feeValue: feeValue,
            tenureMonths: tenure,
          )
        : 0;
    final firstCycle = PaylaterBillingCalculator.routeTransactionToCycle(
      occurredAt: occurredAt,
      billingDay: billingDay,
    );
    final firstCycleLabel = DateFormat('MMM yyyy', 'id_ID')
        .format(DateTime(firstCycle.year, firstCycle.month));
    final lastCycle = firstCycle.addMonths(tenure - 1);
    final lastCycleLabel = DateFormat('MMM yyyy', 'id_ID')
        .format(DateTime(lastCycle.year, lastCycle.month));
    final schedule = PaylaterBillingCalculator.buildSchedule(
      occurredAt: occurredAt,
      billingDay: billingDay,
      principalAmount: principalAmount > 0 ? principalAmount : 0,
      scheme: scheme,
      tenureMonths: tenure,
      installmentFee: totalFee,
    );
    final perMonth = schedule.isNotEmpty ? schedule.first.amount : 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.creditCard,
                size: 15,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 7),
              Text(
                'Skema PayLater',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'Cetak tgl $billingDay',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MihuuChip(
                label: 'Bayar Bulan Depan (1x)',
                selected: scheme == PaylaterPaymentScheme.single,
                onTap: () => onSchemeChanged(PaylaterPaymentScheme.single),
              ),
              MihuuChip(
                label: 'Cicilan',
                selected: scheme == PaylaterPaymentScheme.installment,
                onTap: () => onSchemeChanged(PaylaterPaymentScheme.installment),
              ),
            ],
          ),
          if (scheme == PaylaterPaymentScheme.installment) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final preset in const [3, 6, 12, 24])
                  MihuuChip(
                    label: '$preset bln',
                    selected: tenure == preset,
                    onTap: () => onTenureQuickTap(preset),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: MihuuTextField(
                    controller: tenureController,
                    label: 'Tenor (bulan)',
                    hint: '3',
                    keyboardType: TextInputType.number,
                    onChanged: (_) => onChanged(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Biaya / bunga',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          MihuuPressable(
                            onTap: () => onFeeModeChanged(
                              feeMode == PaylaterFeeMode.flat
                                  ? PaylaterFeeMode.percent
                                  : PaylaterFeeMode.flat,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                feeMode == PaylaterFeeMode.flat ? 'Rp' : '%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: ds.cardBackground,
                          borderRadius: BorderRadius.circular(radius),
                          border: Border.all(
                            color: ds.cardBorder.withValues(alpha: 0.6),
                          ),
                        ),
                        child: TextField(
                          controller: feeController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: feeMode == PaylaterFeeMode.flat
                              ? const [RupiahInputFormatter()]
                              : null,
                          onChanged: (_) => onChanged(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: InputDecoration(
                            prefixText:
                                feeMode == PaylaterFeeMode.flat ? 'Rp ' : null,
                            suffixText:
                                feeMode == PaylaterFeeMode.percent ? '%' : null,
                            hintText: '0',
                            isDense: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: ds.cardBackground.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scheme == PaylaterPaymentScheme.installment && tenure > 1
                      ? 'Masuk siklus $firstCycleLabel s/d $lastCycleLabel'
                      : 'Masuk siklus tagihan $firstCycleLabel',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (principalAmount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    scheme == PaylaterPaymentScheme.installment && tenure > 1
                        ? 'Estimasi ${CurrencyFormatter.format(perMonth)}/bln · Total ${CurrencyFormatter.format(principalAmount + totalFee)}'
                        : 'Tagihan ${CurrencyFormatter.format(principalAmount)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
