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

/// Auto-formats numeric input with Indonesian dot thousand separators
/// (e.g. `5000000` -> `5.000.000`).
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

class DebtFormSheet extends ConsumerStatefulWidget {
  const DebtFormSheet({
    super.key,
    this.initialType = DebtType.debt,
    this.existing,
    this.prefillPrincipal,
    this.prefillTenureMonths,
    this.prefillUpfrontFee,
    this.prefillFlatFee,
    this.prefillInterestRateBps,
    this.prefillInterestMode,
  });

  final DebtType initialType;
  final DebtEntity? existing;
  final int? prefillPrincipal;
  final int? prefillTenureMonths;
  final int? prefillUpfrontFee;
  final int? prefillFlatFee;
  final int? prefillInterestRateBps;
  final DebtInterestMode? prefillInterestMode;

  @override
  ConsumerState<DebtFormSheet> createState() => _DebtFormSheetState();
}

class _DebtFormSheetState extends ConsumerState<DebtFormSheet> {
  static final _numFmt = NumberFormat.decimalPattern('id_ID');

  late DebtType _type;
  late DebtInterestMode _interestMode;
  late DebtPaymentFrequency _paymentFrequency;
  late DebtUpfrontFeeMode _upfrontFeeMode;
  late final TextEditingController _nameController;
  late final TextEditingController _counterpartyController;
  late final TextEditingController _principalController;
  late final TextEditingController _minPaymentController;
  late final TextEditingController _interestPercentController;
  late final TextEditingController _installmentFeeController;
  late final TextEditingController _tenureController;
  late final TextEditingController _upfrontFeeController;
  late final TextEditingController _alreadyPaidController;
  late final TextEditingController _noteController;

  late DateTime _startDate;
  DateTime? _dueDate;
  bool _reminderEnabled = false;
  int _reminderDaysBefore = 3;
  bool _affectWalletBalance = false;
  int? _selectedCardId;
  bool _showDetails = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.initialType;
    _upfrontFeeMode = e?.upfrontFeeMode ?? DebtUpfrontFeeMode.deduct;
    _startDate = e?.startDate ?? DateTime.now();
    _dueDate = e?.dueDate;
    _reminderEnabled = e?.reminderEnabled ?? false;
    _reminderDaysBefore = e?.reminderDaysBefore ?? 3;
    _selectedCardId = e?.cardId;
    _affectWalletBalance = e?.cardId != null;

    if (e != null) {
      _interestMode = e.interestMode;
      // Backward compatibility for records saved before v19.
      if (_interestMode == DebtInterestMode.none) {
        if (e.installmentFee > 0) {
          _interestMode = DebtInterestMode.flatNominal;
        } else if (e.interestRateBps > 0) {
          _interestMode = DebtInterestMode.percentAnnual;
        }
      }
      _paymentFrequency = (e.tenureMonths ?? 0) > 1
          ? DebtPaymentFrequency.monthly
          : e.paymentFrequency;
    } else {
      _interestMode = widget.prefillInterestMode ?? DebtInterestMode.none;
      _paymentFrequency = (widget.prefillTenureMonths ?? 0) > 1
          ? DebtPaymentFrequency.monthly
          : DebtPaymentFrequency.once;
    }

    _nameController = TextEditingController(text: e?.name ?? '');
    _counterpartyController =
        TextEditingController(text: e?.counterparty ?? '');
    final initialPrincipal = e?.principalAmount ?? widget.prefillPrincipal ?? 0;
    _principalController = TextEditingController(
      text: initialPrincipal > 0 ? _numFmt.format(initialPrincipal) : '',
    );
    _minPaymentController = TextEditingController(
      text: e != null && e.minimumPayment > 0
          ? _numFmt.format(e.minimumPayment)
          : '',
    );
    final initialRateBps = e == null
        ? (widget.prefillInterestRateBps ?? 0)
        : (_interestMode == DebtInterestMode.percentMonthly
            ? e.interestRateBps ~/ 12
            : e.interestRateBps);
    _interestPercentController = TextEditingController(
      text: initialRateBps > 0
          ? (initialRateBps / 100).toStringAsFixed(
              initialRateBps % 100 == 0 ? 0 : 2,
            )
          : '',
    );
    final initialFlatFee = e?.installmentFee ?? widget.prefillFlatFee ?? 0;
    _installmentFeeController = TextEditingController(
      text: initialFlatFee > 0 ? _numFmt.format(initialFlatFee) : '',
    );
    final initialTenure = e?.tenureMonths ?? widget.prefillTenureMonths;
    _tenureController = TextEditingController(
      text: initialTenure != null && initialTenure > 0
          ? initialTenure.toString()
          : '',
    );
    final initialUpfrontFee = e?.upfrontFee ?? widget.prefillUpfrontFee ?? 0;
    _upfrontFeeController = TextEditingController(
      text: initialUpfrontFee > 0 ? _numFmt.format(initialUpfrontFee) : '',
    );
    _alreadyPaidController = TextEditingController();
    _noteController = TextEditingController(text: e?.note ?? '');

    _showDetails = (e != null &&
            (_interestMode != DebtInterestMode.none ||
                e.tenureMonths != null ||
                e.upfrontFee > 0 ||
                e.minimumPayment > 0)) ||
        (widget.prefillTenureMonths != null && widget.prefillTenureMonths! > 0) ||
        (widget.prefillUpfrontFee != null && widget.prefillUpfrontFee! > 0) ||
        (widget.prefillFlatFee != null && widget.prefillFlatFee! > 0) ||
        (widget.prefillInterestRateBps != null &&
            widget.prefillInterestRateBps! > 0);

    for (final c in [
      _principalController,
      _interestPercentController,
      _installmentFeeController,
      _tenureController,
      _upfrontFeeController,
      _alreadyPaidController,
    ]) {
      c.addListener(_onCalcChanged);
    }
  }

  void _onCalcChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _counterpartyController.dispose();
    _principalController.dispose();
    _minPaymentController.dispose();
    _interestPercentController.dispose();
    _installmentFeeController.dispose();
    _tenureController.dispose();
    _upfrontFeeController.dispose();
    _alreadyPaidController.dispose();
    _noteController.dispose();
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

  bool get _isPercentMode =>
      _interestMode == DebtInterestMode.percentMonthly ||
      _interestMode == DebtInterestMode.percentAnnual;

  int get _effectiveTenure {
    final raw = _parseInt(_tenureController.text);
    return raw > 0 ? raw : 1;
  }

  bool get _isMonthlyDueDate =>
      _paymentFrequency == DebtPaymentFrequency.monthly ||
      _parseInt(_tenureController.text) > 1;

  /// Computes preview totals without double-counting interest schemes.
  ({
    int principal,
    int upfrontFee,
    int interestFee,
    int totalPayable,
    int monthlyEstimate,
    int alreadyPaid,
    int annualRateBps,
    int flatFee,
  }) _computeSummary() {
    final principal = _parseInt(_principalController.text);
    final upfrontFee = _parseInt(_upfrontFeeController.text);
    final tenure = _effectiveTenure;
    final alreadyPaid = _parseInt(_alreadyPaidController.text);

    int annualRateBps = 0;
    int flatFee = 0;
    int interestFee = 0;

    switch (_interestMode) {
      case DebtInterestMode.none:
        break;
      case DebtInterestMode.percentMonthly:
        final monthlyBps = _parseInterestBps(_interestPercentController.text);
        annualRateBps = monthlyBps * 12;
        interestFee = (principal * annualRateBps * tenure + 60000) ~/ 120000;
      case DebtInterestMode.percentAnnual:
        annualRateBps = _parseInterestBps(_interestPercentController.text);
        interestFee = (principal * annualRateBps * tenure + 60000) ~/ 120000;
      case DebtInterestMode.flatNominal:
        flatFee = _parseInt(_installmentFeeController.text);
        interestFee = flatFee;
    }

    final upfrontInTotal =
        _upfrontFeeMode == DebtUpfrontFeeMode.addToTotal ? upfrontFee : 0;
    final totalPayable = principal + upfrontInTotal + interestFee;
    final monthlyEstimate =
        tenure > 0 ? (totalPayable + tenure - 1) ~/ tenure : totalPayable;

    return (
      principal: principal,
      upfrontFee: upfrontFee,
      interestFee: interestFee,
      totalPayable: totalPayable,
      monthlyEstimate: monthlyEstimate,
      alreadyPaid: alreadyPaid,
      annualRateBps: annualRateBps,
      flatFee: flatFee,
    );
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
      title: 'Pilih Tanggal Mulai',
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: _dueDate ?? _startDate.add(const Duration(days: 30)),
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 30),
      title: 'Pilih Jatuh Tempo',
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final counterparty = _counterpartyController.text.trim();
    final calc = _computeSummary();
    final tenureText = _tenureController.text.trim();
    final tenureRaw = _parseInt(tenureText);

    if (name.isEmpty || counterparty.isEmpty || calc.principal <= 0) {
      showMihuuToast(
        context,
        'Lengkapi nama, pihak terkait, dan nominal pokok (> 0) ya',
        type: MihuuToastType.warning,
      );
      return;
    }

    if (tenureText.isNotEmpty && tenureRaw < 1) {
      showMihuuToast(
        context,
        'Tenor minimal 1 bulan',
        type: MihuuToastType.warning,
      );
      return;
    }

    if (widget.existing == null && calc.alreadyPaid > calc.totalPayable) {
      showMihuuToast(
        context,
        'Nominal sudah dibayar tidak boleh melebihi total tagihan',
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
      final tenureMonths =
          _paymentFrequency == DebtPaymentFrequency.monthly && tenureRaw > 0
              ? tenureRaw
              : (_isPercentMode && calc.annualRateBps > 0 ? 1 : null);
      final hasFixedTenure = tenureMonths != null && tenureMonths > 0;
      final minPay = _type == DebtType.debt
          ? (hasFixedTenure
              ? calc.monthlyEstimate
              : _parseInt(_minPaymentController.text))
          : 0;
      final freq = (tenureMonths ?? 0) > 1
          ? DebtPaymentFrequency.monthly
          : _paymentFrequency;
      final reminderOn = _dueDate != null && _reminderEnabled;
      final reminderDays = reminderOn ? _reminderDaysBefore : null;
      final existing = widget.existing;

      if (existing == null) {
        await repo.addDebt(
          name: name,
          counterparty: counterparty,
          type: _type,
          principalAmount: calc.principal,
          minimumPayment: minPay,
          interestRateBps: calc.annualRateBps,
          tenureMonths: tenureMonths,
          upfrontFee: calc.upfrontFee,
          upfrontFeeMode: _upfrontFeeMode,
          installmentFee: calc.flatFee,
          startDate: _startDate,
          interestMode: _interestMode,
          paymentFrequency: freq,
          reminderEnabled: reminderOn,
          reminderDaysBefore: reminderDays,
          cardId: _affectWalletBalance ? _selectedCardId : null,
          affectWalletBalance: _affectWalletBalance,
          initialPaidAmount: calc.alreadyPaid,
          dueDate: _dueDate,
          note: _noteController.text,
        );
      } else {
        await repo.updateDebt(
          id: existing.id,
          name: name,
          counterparty: counterparty,
          type: _type,
          principalAmount: calc.principal,
          minimumPayment: minPay,
          interestRateBps: calc.annualRateBps,
          tenureMonths: tenureMonths,
          upfrontFee: calc.upfrontFee,
          upfrontFeeMode: _upfrontFeeMode,
          installmentFee: calc.flatFee,
          lateFee: existing.lateFee,
          referenceId: existing.referenceId,
          startDate: _startDate,
          interestMode: _interestMode,
          paymentFrequency: freq,
          reminderEnabled: reminderOn,
          reminderDaysBefore: reminderDays,
          cardId: _affectWalletBalance ? _selectedCardId : null,
          dueDate: _dueDate,
          note: _noteController.text,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        showMihuuToast(
          context,
          'Gagal menyimpan catatan. Pastikan data dan saldo dompet valid ya.',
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
    final isEdit = widget.existing != null;
    final dateFmt = DateFormat('d MMM yyyy', 'id_ID');
    final cards = ref.watch(cardsListProvider).value ?? const [];
    final calc = _computeSummary();
    final showPreview = calc.principal > 0;
    final isDebt = _type == DebtType.debt;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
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
                isEdit ? 'Edit Catatan' : 'Catat Utang / Piutang',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              // 1. Intuitive Tab Selector with sub-labels
              Row(
                children: [
                  Expanded(
                    child: _TypeOptionCard(
                      label: 'Utang',
                      subtitle: 'Harus dibayar',
                      icon: LucideIcons.arrowUpFromLine,
                      selected: isDebt,
                      accentColor: ds.expenseColor,
                      surfaceColor: ds.expenseSurface,
                      onTap: () => setState(() => _type = DebtType.debt),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TypeOptionCard(
                      label: 'Piutang',
                      subtitle: 'Akan diterima',
                      icon: LucideIcons.arrowDownToLine,
                      selected: !isDebt,
                      accentColor: ds.incomeColor,
                      surfaceColor: ds.incomeSurface,
                      onTap: () => setState(() => _type = DebtType.receivable),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // 2. Main compact fields (* = wajib)
              MihuuTextField(
                controller: _nameController,
                label: 'Nama catatan*',
                hint: isDebt
                    ? 'Contoh Cicilan Laptop, Paylater'
                    : 'Contoh Pinjaman Budi',
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: _counterpartyController,
                label: isDebt ? 'Berutang kepada*' : 'Dipinjamkan kepada*',
                hint: 'Nama orang atau instansi',
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: _principalController,
                label: 'Nominal pokok (Rp)*',
                hint: 'Contoh 5.000.000',
                prefixIcon: LucideIcons.wallet,
                keyboardType: TextInputType.number,
                inputFormatters: [_RupiahInputFormatter()],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateFieldBox(
                      label: 'Tanggal mulai',
                      value: dateFmt.format(_startDate),
                      hasValue: true,
                      onTap: _pickStartDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DateFieldBox(
                      label: _isMonthlyDueDate
                          ? 'Jatuh tempo bulanan'
                          : 'Jatuh tempo',
                      value: _dueDate != null
                          ? dateFmt.format(_dueDate!)
                          : 'Pilih tanggal',
                      hasValue: _dueDate != null,
                      onTap: _pickDueDate,
                    ),
                  ),
                ],
              ),
              if (_dueDate != null) ...[
                const SizedBox(height: 10),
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
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.bell,
                            size: 16,
                            color: _reminderEnabled
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pengingat jatuh tempo',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          Switch.adaptive(
                            value: _reminderEnabled,
                            onChanged: (v) =>
                                setState(() => _reminderEnabled = v),
                          ),
                        ],
                      ),
                      if (_reminderEnabled) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            MihuuChip(
                              label: 'H-3',
                              selected: _reminderDaysBefore == 3,
                              onTap: () =>
                                  setState(() => _reminderDaysBefore = 3),
                            ),
                            const SizedBox(width: 8),
                            MihuuChip(
                              label: 'H-1',
                              selected: _reminderDaysBefore == 1,
                              onTap: () =>
                                  setState(() => _reminderDaysBefore = 1),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              // 3. Wallet integration toggle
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
                                        'Aktifkan jika ini pinjaman/piutang baru agar saldo dompet ikut berubah otomatis. Matikan jika hanya mencatat cicilan lama yang sudah berjalan.',
                                  ),
                                ],
                              ),
                              Text(
                                isDebt
                                    ? 'Saldo dompet bertambah saat disimpan'
                                    : 'Saldo dompet berkurang saat disimpan',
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
                          onChanged: isEdit
                              ? null
                              : (v) {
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
                        enabled: !isEdit,
                        onSelected: (v) => setState(() => _selectedCardId = v),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: _noteController,
                label: 'Catatan',
                hint: 'Detail tambahan, nomor kontrak, atau referensi',
                maxLines: 2,
              ),
              const SizedBox(height: 14),
              // 4. Collapsible Accordion: Detail Cicilan & Biaya
              MihuuPressable(
                onTap: () => setState(() => _showDetails = !_showDetails),
                pressedScale: 0.99,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(ds.buttonRadius),
                    border: Border.all(
                      color: ds.cardBorder.withValues(alpha: 0.72),
                      width: ds.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.slidersHorizontal,
                        size: 16,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Detail Cicilan & Biaya',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      Icon(
                        _showDetails
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        size: 16,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showDetails) ...[
                const SizedBox(height: 12),
                Text(
                  'Frekuensi Pembayaran',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    MihuuChip(
                      label: 'Sekali bayar',
                      selected: !_isMonthlyDueDate,
                      onTap: () => setState(() {
                        _paymentFrequency = DebtPaymentFrequency.once;
                        _tenureController.clear();
                      }),
                    ),
                    const SizedBox(width: 8),
                    MihuuChip(
                      label: 'Bulanan',
                      selected: _isMonthlyDueDate,
                      onTap: () => setState(
                        () => _paymentFrequency = DebtPaymentFrequency.monthly,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Skema Bunga',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const DebtInfoIconButton(
                      title: 'Skema Bunga',
                      description:
                          'Pilih "Persen" jika aplikasi pinjaman menampilkan bunga dalam %/bln atau %/thn. Pilih "Nominal Flat" jika langsung tertulis total biaya cicilan dalam Rupiah.',
                      example:
                          'Contoh: Pinjam Rp700.000 dengan biaya cicilan Rp75.599 -> pilih Nominal Flat.',
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    MihuuChip(
                      label: 'Tanpa Bunga',
                      selected: _interestMode == DebtInterestMode.none,
                      onTap: () => setState(
                        () => _interestMode = DebtInterestMode.none,
                      ),
                    ),
                    MihuuChip(
                      label: 'Persen',
                      selected: _isPercentMode,
                      onTap: () => setState(() {
                        if (!_isPercentMode) {
                          _interestMode = DebtInterestMode.percentAnnual;
                        }
                      }),
                    ),
                    MihuuChip(
                      label: 'Nominal Flat (Rp)',
                      selected: _interestMode == DebtInterestMode.flatNominal,
                      onTap: () => setState(
                        () => _interestMode = DebtInterestMode.flatNominal,
                      ),
                    ),
                  ],
                ),
                if (_isPercentMode) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: MihuuTextField(
                          controller: _interestPercentController,
                          label: _interestMode ==
                                  DebtInterestMode.percentMonthly
                              ? 'Bunga (%/bln)'
                              : 'Bunga (%/thn)',
                          hint: '0',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      MihuuChip(
                        label: '%/bln',
                        selected:
                            _interestMode == DebtInterestMode.percentMonthly,
                        onTap: () => setState(
                          () => _interestMode = DebtInterestMode.percentMonthly,
                        ),
                      ),
                      const SizedBox(width: 6),
                      MihuuChip(
                        label: '%/thn',
                        selected:
                            _interestMode == DebtInterestMode.percentAnnual,
                        onTap: () => setState(
                          () => _interestMode = DebtInterestMode.percentAnnual,
                        ),
                      ),
                    ],
                  ),
                ],
                if (_interestMode == DebtInterestMode.flatNominal) ...[
                  const SizedBox(height: 10),
                  MihuuTextField(
                    controller: _installmentFeeController,
                    label: 'Total biaya cicilan / bunga flat (Rp)',
                    hint: 'Contoh 75.599',
                    keyboardType: TextInputType.number,
                    inputFormatters: [_RupiahInputFormatter()],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (_isMonthlyDueDate) ...[
                      Expanded(
                        child: MihuuTextField(
                          controller: _tenureController,
                          label: 'Tenor (bulan)',
                          hint: '1',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: MihuuTextField(
                        controller: _upfrontFeeController,
                        label: 'Biaya admin (Rp)',
                        hint: '0',
                        keyboardType: TextInputType.number,
                        inputFormatters: [_RupiahInputFormatter()],
                      ),
                    ),
                  ],
                ),
                if (calc.upfrontFee > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Perlakuan biaya admin',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const DebtInfoIconButton(
                        title: 'Perlakuan Biaya Admin',
                        description:
                            'Potong dari pencairan: biaya admin langsung dikurangi dari uang yang kamu terima, total tagihan tetap. Tambah ke tagihan: biaya admin ikut ditagihkan di cicilan.',
                        example:
                            'Contoh pinjam Rp500.000, admin Rp14.000:\n• Potong dari pencairan -> cair Rp486.000, tagihan Rp500.000\n• Tambah ke tagihan -> cair Rp500.000, tagihan Rp514.000',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      MihuuChip(
                        label: 'Potong dari pencairan',
                        selected: _upfrontFeeMode == DebtUpfrontFeeMode.deduct,
                        onTap: () => setState(
                          () => _upfrontFeeMode = DebtUpfrontFeeMode.deduct,
                        ),
                      ),
                      MihuuChip(
                        label: 'Tambah ke tagihan',
                        selected:
                            _upfrontFeeMode == DebtUpfrontFeeMode.addToTotal,
                        onTap: () => setState(
                          () =>
                              _upfrontFeeMode = DebtUpfrontFeeMode.addToTotal,
                        ),
                      ),
                    ],
                  ),
                ],
                if (!isEdit) ...[
                  const SizedBox(height: 12),
                  MihuuTextField(
                    controller: _alreadyPaidController,
                    label: 'Sudah dibayar (Rp)',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [_RupiahInputFormatter()],
                  ),
                ],
                if (isDebt &&
                    !(_isMonthlyDueDate &&
                        _parseInt(_tenureController.text) > 0)) ...[
                  const SizedBox(height: 12),
                  MihuuTextField(
                    controller: _minPaymentController,
                    label: 'Cicilan min/bln (Rp)',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [_RupiahInputFormatter()],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Digunakan untuk simulasi pelunasan Snowball vs Avalanche.',
                    style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                  ),
                ],
              ],
              // 5. Live Preview Card
              if (showPreview) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (isDebt ? ds.expenseSurface : ds.incomeSurface)
                        .withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(ds.buttonRadius),
                    border: Border.all(
                      color: (isDebt ? ds.expenseColor : ds.incomeColor)
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isDebt ? 'Total Kewajiban' : 'Total Piutang',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(calc.totalPayable),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isDebt ? ds.expenseColor : ds.incomeColor,
                            ),
                          ),
                        ],
                      ),
                      if (_isMonthlyDueDate) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Estimasi Cicilan/bln',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(calc.monthlyEstimate),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (!isEdit && calc.alreadyPaid > 0) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Sisa Tagihan',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(
                                (calc.totalPayable - calc.alreadyPaid)
                                    .clamp(0, calc.totalPayable),
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              MihuuButton(
                label: _saving
                    ? 'Menyimpan...'
                    : (isEdit ? 'Simpan Perubahan' : 'Simpan'),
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

class _TypeOptionCard extends StatelessWidget {
  const _TypeOptionCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.accentColor,
    required this.surfaceColor,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color accentColor;
  final Color surfaceColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? surfaceColor
              : cs.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(ds.buttonRadius),
          border: Border.all(
            color: selected
                ? accentColor.withValues(alpha: 0.45)
                : ds.cardBorder.withValues(alpha: 0.7),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? accentColor : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected ? accentColor : cs.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: selected
                          ? accentColor.withValues(alpha: 0.85)
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateFieldBox extends StatelessWidget {
  const _DateFieldBox({
    required this.label,
    required this.value,
    required this.hasValue,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool hasValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        MihuuPressable(
          onTap: onTap,
          pressedScale: 0.985,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                  size: 16,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: hasValue ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
