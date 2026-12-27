import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../domain/entities/debt_entity.dart';
import '../providers/debt_providers.dart';
import 'debt_guide_sheets.dart';
import 'debt_wallet_picker.dart';

class _RupiahInputFormatter extends TextInputFormatter {
  static final _fmt = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final parsed = int.tryParse(digits);
    if (parsed == null) return oldValue;
    final formatted = _fmt.format(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class DebtPaymentSheet extends ConsumerStatefulWidget {
  const DebtPaymentSheet({
    super.key,
    required this.debt,
    this.suggestedInstallmentAmount,
    this.installmentIndex,
    this.initialPaidAt,
    this.existingPayment,
  });

  final DebtEntity debt;
  final int? suggestedInstallmentAmount;
  final int? installmentIndex;
  final DateTime? initialPaidAt;
  final DebtPaymentEntity? existingPayment;

  @override
  ConsumerState<DebtPaymentSheet> createState() => _DebtPaymentSheetState();
}

class _DebtPaymentSheetState extends ConsumerState<DebtPaymentSheet> {
  static final _numFmt = NumberFormat.decimalPattern('id_ID');

  late final TextEditingController _amountController;
  late final TextEditingController _lateFeeController;
  late final TextEditingController _noteController;
  late DateTime _paidAt;
  bool _affectWalletBalance = false;
  int? _selectedCardId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPayment;
    final initAmount = existing?.amount ?? widget.suggestedInstallmentAmount;
    _amountController = TextEditingController(
      text: initAmount != null && initAmount > 0
          ? _numFmt.format(initAmount)
          : '',
    );
    _lateFeeController = TextEditingController(
      text: existing != null && existing.lateFee > 0
          ? _numFmt.format(existing.lateFee)
          : '',
    );
    _noteController = TextEditingController(
      text: existing?.note ??
          (widget.installmentIndex != null
              ? 'Cicilan ke-${widget.installmentIndex}'
              : ''),
    );
    _paidAt = existing?.paidAt ?? widget.initialPaidAt ?? DateTime.now();
    _selectedCardId = existing?.cardId ?? widget.debt.cardId;
    _affectWalletBalance = existing?.cardId != null;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _lateFeeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int _parseInt(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  void _setAmount(int value) {
    setState(() => _amountController.text = _numFmt.format(value));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
      title: 'Pilih Tanggal Pembayaran',
    );
    if (picked != null) {
      setState(() => _paidAt = picked);
    }
  }

  Future<void> _save() async {
    final amount = _parseInt(_amountController.text);
    final lateFee = _parseInt(_lateFeeController.text);
    final existing = widget.existingPayment;
    final maxAllowed =
        widget.debt.remainingAmount + (existing?.amount ?? 0);

    if (amount <= 0) {
      showMihuuToast(
        context,
        'Masukkan nominal pembayaran lebih dari 0 ya',
        type: MihuuToastType.warning,
      );
      return;
    }

    if (lateFee < 0) {
      showMihuuToast(
        context,
        'Denda tidak boleh negatif',
        type: MihuuToastType.warning,
      );
      return;
    }

    if (maxAllowed > 0 && amount > maxAllowed) {
      showMihuuToast(
        context,
        'Nominal pembayaran tidak boleh melebihi sisa tagihan',
        type: MihuuToastType.warning,
      );
      return;
    }

    if (_affectWalletBalance && _selectedCardId == null) {
      showMihuuToast(
        context,
        'Pilih dompet terlebih dahulu',
        type: MihuuToastType.warning,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(debtRepositoryProvider);
      final idx = existing?.installmentIndex ?? widget.installmentIndex;
      if (existing == null) {
        await repo.addPayment(
          debtId: widget.debt.id,
          amount: amount,
          lateFee: lateFee,
          installmentIndex: idx,
          paidAt: _paidAt,
          cardId: _affectWalletBalance ? _selectedCardId : null,
          affectWalletBalance: _affectWalletBalance,
          note: _noteController.text,
        );
      } else {
        await repo.updatePayment(
          paymentId: existing.id,
          amount: amount,
          lateFee: lateFee,
          installmentIndex: idx,
          paidAt: _paidAt,
          cardId: _affectWalletBalance ? _selectedCardId : null,
          affectWalletBalance: _affectWalletBalance,
          note: _noteController.text,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        showMihuuToast(
          context,
          'Gagal menyimpan pembayaran. Pastikan saldo dompet mencukupi ya.',
          type: MihuuToastType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final isDebt = widget.debt.type == DebtType.debt;
    final isEdit = widget.existingPayment != null;
    final remaining = widget.debt.remainingAmount +
        (widget.existingPayment?.amount ?? 0);
    final half = remaining ~/ 2;
    final suggested = widget.suggestedInstallmentAmount;
    final dateFmt = DateFormat('d MMM yyyy', 'id_ID');
    final entered = _parseInt(_amountController.text);
    final cards = ref.watch(cardsListProvider).value ?? const [];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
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
                    color: ds.cardBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit
                    ? 'Edit Pembayaran'
                    : (isDebt ? 'Catat Cicilan' : 'Terima Pembayaran'),
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  widget.debt.name,
                  if (widget.installmentIndex != null)
                    'Cicilan #${widget.installmentIndex}',
                  'Sisa ${CurrencyFormatter.format(remaining)}',
                ].join(' • '),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              MihuuTextField(
                controller: _amountController,
                label: 'Nominal pembayaran (Rp)*',
                hint: 'Contoh 250.000',
                prefixIcon: LucideIcons.wallet,
                keyboardType: TextInputType.number,
                inputFormatters: [_RupiahInputFormatter()],
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (suggested != null && suggested > 0)
                    MihuuChip(
                      label:
                          'Cicilan bulan ini (${CurrencyFormatter.format(suggested)})',
                      selected: entered == suggested,
                      onTap: () => _setAmount(suggested),
                    ),
                  if (half > 0)
                    MihuuChip(
                      label: '50% (${CurrencyFormatter.format(half)})',
                      selected: entered == half,
                      onTap: () => _setAmount(half),
                    ),
                  if (remaining > 0)
                    MihuuChip(
                      label: 'Lunasi Semua',
                      selected: entered == remaining,
                      onTap: () => _setAmount(remaining),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Tanggal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              MihuuPressable(
                onTap: _pickDate,
                pressedScale: 0.985,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(ds.buttonRadius),
                    border: Border.all(
                      color: ds.cardBorder.withValues(alpha: 0.72),
                      width: ds.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.calendar,
                        size: 18,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        dateFmt.format(_paidAt),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Wallet integration toggle
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(ds.buttonRadius),
                  border: Border.all(
                    color: ds.cardBorder.withValues(alpha: 0.65),
                    width: ds.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.creditCard,
                          size: 16,
                          color: _affectWalletBalance
                              ? cs.primary
                              : cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Pengaruhi saldo dompet?',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                  const DebtInfoIconButton(
                                    title: 'Pengaruhi Saldo Dompet',
                                    description:
                                        'Aktifkan jika pembayaran ini benar-benar keluar/masuk dari dompet sekarang. Matikan jika hanya menandai histori cicilan lama agar saldo tidak terpotong dua kali.',
                                  ),
                                ],
                              ),
                              Text(
                                isDebt
                                    ? 'Saldo dompet berkurang saat disimpan'
                                    : 'Saldo dompet bertambah saat disimpan',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _affectWalletBalance,
                          inactiveTrackColor:
                              cs.onSurface.withValues(alpha: 0.22),
                          inactiveThumbColor: cs.onSurfaceVariant,
                          onChanged: (v) {
                            setState(() {
                              _affectWalletBalance = v;
                              if (v &&
                                  _selectedCardId == null &&
                                  cards.isNotEmpty) {
                                _selectedCardId = cards.first.id;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                    if (_affectWalletBalance && cards.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      DebtWalletPickerField(
                        cards: cards,
                        selectedCardId: _selectedCardId,
                        onSelected: (v) => setState(() => _selectedCardId = v),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: _lateFeeController,
                label: 'Denda / biaya tambahan (Rp)',
                hint: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [_RupiahInputFormatter()],
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: _noteController,
                label: 'Catatan',
                hint: 'Contoh Cicilan ke-1 via transfer',
              ),
              const SizedBox(height: 20),
              MihuuButton(
                label: _saving
                    ? 'Menyimpan...'
                    : (isEdit ? 'Simpan Perubahan' : 'Simpan Pembayaran'),
                expand: true,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
