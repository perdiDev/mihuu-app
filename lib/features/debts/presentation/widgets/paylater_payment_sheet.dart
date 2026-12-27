import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/paylater_entities.dart';
import '../../../cards/domain/repositories/card_repository.dart';
import '../../../cards/domain/usecases/paylater_billing_calculator.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../../cards/presentation/widgets/card_icon_helper.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';

Future<bool?> showPaylaterPaymentSheet(
  BuildContext context, {
  required PaylaterAccountSummary account,
  required PaylaterMonthlyStatement statement,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PaylaterPaymentSheet(
      account: account,
      statement: statement,
    ),
  );
}

class PaylaterPaymentSheet extends ConsumerStatefulWidget {
  const PaylaterPaymentSheet({
    super.key,
    required this.account,
    required this.statement,
  });

  final PaylaterAccountSummary account;
  final PaylaterMonthlyStatement statement;

  @override
  ConsumerState<PaylaterPaymentSheet> createState() =>
      _PaylaterPaymentSheetState();
}

class _PaylaterPaymentSheetState extends ConsumerState<PaylaterPaymentSheet> {
  final _amountCtrl = TextEditingController();
  final _lateFeeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  int? _sourceCardId;
  DateTime _paidAt = DateTime.now();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final remaining = widget.statement.remainingAmount;
    if (remaining > 0) {
      _amountCtrl.text =
          RupiahInputFormatter.formatDigits(remaining.toString());
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _lateFeeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int _parseDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  Future<void> _pickDate() async {
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() => _paidAt = picked);
  }

  int? _resolveCategoryId(List<CategoryEntity> categories, List<String> prefs) {
    for (final name in prefs) {
      for (final c in categories) {
        if (c.name.toLowerCase().contains(name.toLowerCase())) {
          return c.id;
        }
      }
    }
    return categories.isNotEmpty ? categories.first.id : null;
  }

  Future<void> _submit() async {
    final amount = _parseDigits(_amountCtrl.text);
    final lateFee = _parseDigits(_lateFeeCtrl.text);
    if (amount <= 0) {
      setState(() => _error = 'Masukkan nominal pembayaran lebih dari Rp0 ya.');
      return;
    }

    final remainingBill = widget.statement.remainingPrincipal +
        widget.statement.remainingInterest;
    if (remainingBill > 0 && amount > remainingBill) {
      setState(
        () => _error =
            'Nominal melebihi sisa tagihan siklus ini (${CurrencyFormatter.format(remainingBill)}). Pilih siklus berikutnya atau menu pelunasan untuk membayar lebih.',
      );
      return;
    }

    final sourceCards = (ref.read(cardsListProvider).value ?? const [])
        .where((c) => !c.isPaylater && c.id != widget.account.cardId)
        .toList();
    if (sourceCards.isEmpty) {
      setState(
        () => _error = 'Belum ada dompet sumber (Bank/E-Wallet/Tunai).',
      );
      return;
    }
    final sourceCard = sourceCards.firstWhere(
      (c) => c.id == _sourceCardId,
      orElse: () => sourceCards.first,
    );

    final expenseCats =
        await ref.read(categoriesByTypeProvider(TransactionKind.expense).future);
    final incomeCats =
        await ref.read(categoriesByTypeProvider(TransactionKind.income).future);

    final expenseCatId = _resolveCategoryId(expenseCats, ['tagihan', 'lainnya']);
    final incomeCatId = _resolveCategoryId(incomeCats, ['lainnya']);
    final interestCatId =
        _resolveCategoryId(expenseCats, ['bunga', 'biaya', 'tagihan', 'lainnya']);
    final lateFeeCatId =
        _resolveCategoryId(expenseCats, ['denda', 'tagihan', 'lainnya']);

    if (expenseCatId == null || incomeCatId == null) {
      setState(() => _error = 'Kategori transaksi belum siap. Coba sebentar ya.');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });

    try {
      final split = PaylaterBillingCalculator.splitPaymentPrincipalInterest(
        paymentAmount: amount,
        remainingPrincipal: widget.statement.remainingPrincipal,
        remainingInterest: widget.statement.remainingInterest,
      );
      await ref.read(paylaterRepositoryProvider).recordBillPayment(
            paylaterCardId: widget.account.cardId,
            paylaterCardName: widget.account.cardName,
            sourceCardId: sourceCard.id,
            sourceCardName: sourceCard.name,
            billingYear: widget.statement.billingYear,
            billingMonth: widget.statement.billingMonth,
            amount: amount,
            principalPaid: split.principalPaid,
            interestPaid: split.interestPaid,
            lateFee: lateFee,
            paidAt: _paidAt,
            expenseCategoryId: expenseCatId,
            incomeCategoryId: incomeCatId,
            interestCategoryId: split.interestPaid > 0 ? interestCatId : null,
            lateFeeCategoryId: lateFee > 0 ? lateFeeCatId : null,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          );
      if (!mounted) return;
      showMihuuToast(
        context,
        'Tagihan ${widget.account.cardName} berhasil dibayar.',
      );
      Navigator.of(context).pop(true);
    } on CardFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final summaries = ref.watch(cardBalanceSummariesProvider).value ?? const [];
    // Keep category streams alive while the sheet is open so submit resolves immediately.
    ref.watch(categoriesByTypeProvider(TransactionKind.expense));
    ref.watch(categoriesByTypeProvider(TransactionKind.income));
    final sourceCards = summaries
        .where((s) => !s.card.isPaylater && s.card.id != widget.account.cardId)
        .toList();
    if (_sourceCardId == null && sourceCards.isNotEmpty) {
      _sourceCardId = sourceCards.first.card.id;
    }

    final cycleLabel = DateFormat('MMMM yyyy', 'id_ID').format(
      DateTime(widget.statement.billingYear, widget.statement.billingMonth),
    );
    final dateLabel = DateFormat('d MMM yyyy', 'id_ID').format(_paidAt);
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: ds.cardBorder.withValues(alpha: 0.7)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bayar Tagihan',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.account.cardName} · $cycleLabel',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: 'Tutup',
                  size: 36,
                  iconSize: 18,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Text(
                'Pembayaran pokok dicatat sebagai Transfer agar tidak terhitung ganda. Sisa tagihan ${CurrencyFormatter.format(widget.statement.remainingAmount)}.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Dompet sumber pembayaran',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (sourceCards.isEmpty)
              Text(
                'Tambahkan dompet Bank, E-Wallet, atau Tunai dulu ya.',
                style: TextStyle(color: ds.expenseColor, fontSize: 12.5),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < sourceCards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      MihuuChip(
                        label: sourceCards[i].card.name,
                        icon: cardIconFromKey(sourceCards[i].card.iconKey),
                        selected: _sourceCardId == sourceCards[i].card.id,
                        onTap: () => setState(
                          () => _sourceCardId = sourceCards[i].card.id,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Text(
              'Nominal pembayaran',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: ds.cardBorder.withValues(alpha: 0.6)),
              ),
              child: TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: const [RupiahInputFormatter()],
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  hintText: '0',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tanggal bayar',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      MihuuPressable(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(radius),
                            border: Border.all(
                              color: ds.cardBorder.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.calendar,
                                size: 15,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  dateLabel,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Denda (opsional)',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(radius),
                          border: Border.all(
                            color: ds.cardBorder.withValues(alpha: 0.6),
                          ),
                        ),
                        child: TextField(
                          controller: _lateFeeCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [RupiahInputFormatter()],
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: const InputDecoration(
                            prefixText: 'Rp ',
                            hintText: '0',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MihuuTextField(
              controller: _noteCtrl,
              label: 'Catatan (opsional)',
              hint: 'Mis. bayar lewat m-banking',
              textCapitalization: TextCapitalization.sentences,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(
                  color: ds.expenseColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            MihuuButton(
              label: _saving ? 'Menyimpan...' : 'Bayar Tagihan',
              icon: LucideIcons.check,
              expand: true,
              height: 48,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
