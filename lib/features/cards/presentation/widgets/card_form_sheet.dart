import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/month_year_grid_picker.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/entities/paylater_entities.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/usecases/paylater_billing_calculator.dart';
import '../providers/card_providers.dart';
import '../providers/paylater_providers.dart';
import 'card_icon_helper.dart';
import 'wallet_card_surface.dart';

class _WalletPreset {
  const _WalletPreset({
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorHex,
  });

  final String name;
  final CardType kind;
  final String iconKey;
  final int colorHex;
}

const List<_WalletPreset> _quickPresets = [
  _WalletPreset(
    name: 'Tunai',
    kind: CardType.cash,
    iconKey: 'payments',
    colorHex: 0xFF2E6F4E,
  ),
  _WalletPreset(
    name: 'BCA',
    kind: CardType.bank,
    iconKey: 'account_balance',
    colorHex: 0xFF3B6EA5,
  ),
  _WalletPreset(
    name: 'Mandiri',
    kind: CardType.bank,
    iconKey: 'account_balance',
    colorHex: 0xFF2F7E82,
  ),
  _WalletPreset(
    name: 'BRI',
    kind: CardType.bank,
    iconKey: 'account_balance',
    colorHex: 0xFF475569,
  ),
  _WalletPreset(
    name: 'GoPay',
    kind: CardType.ewallet,
    iconKey: 'account_balance_wallet',
    colorHex: 0xFF2F7E82,
  ),
  _WalletPreset(
    name: 'OVO',
    kind: CardType.ewallet,
    iconKey: 'account_balance_wallet',
    colorHex: 0xFF8C6FB8,
  ),
  _WalletPreset(
    name: 'DANA',
    kind: CardType.ewallet,
    iconKey: 'account_balance_wallet',
    colorHex: 0xFF3B6EA5,
  ),
  _WalletPreset(
    name: 'ShopeePay',
    kind: CardType.ewallet,
    iconKey: 'account_balance_wallet',
    colorHex: 0xFFC97B3A,
  ),
  _WalletPreset(
    name: 'Tabungan',
    kind: CardType.savings,
    iconKey: 'savings',
    colorHex: 0xFFB85D72,
  ),
  _WalletPreset(
    name: 'PayLater',
    kind: CardType.paylater,
    iconKey: 'credit_card',
    colorHex: 0xFF8C6FB8,
  ),
];

class _OpeningBalanceDraft {
  _OpeningBalanceDraft({
    required this.year,
    required this.month,
    String initialAmountText = '',
  }) : amountController = TextEditingController(text: initialAmountText);

  int year;
  int month;
  final TextEditingController amountController;

  int get parsedAmount {
    final raw = amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (raw.isEmpty) return 0;
    return RupiahInputFormatter.parse(raw) ?? 0;
  }

  void dispose() {
    amountController.dispose();
  }
}

Future<void> showCardFormSheet(
  BuildContext context, {
  CardEntity? existing,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => CardFormSheet(existing: existing),
    ),
  );
}

class CardFormSheet extends ConsumerStatefulWidget {
  const CardFormSheet({super.key, this.existing});

  final CardEntity? existing;

  @override
  ConsumerState<CardFormSheet> createState() => _CardFormSheetState();
}

class _CardFormSheetState extends ConsumerState<CardFormSheet> {
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _remainingLimitController = TextEditingController();
  final _billingDayController = TextEditingController();
  final _dueDayController = TextEditingController();
  final List<_OpeningBalanceDraft> _openingBalances = [];

  late CardType _kind;
  late String _iconKey;
  late int _colorHex;
  bool _isHidden = false;
  bool _loadedOpeningBalances = false;
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _nameController.text = existing.name;
      _balanceController.text = RupiahInputFormatter.formatDigits(
        existing.initialBalance.toString(),
      );
      _creditLimitController.text = existing.creditLimit > 0
          ? RupiahInputFormatter.formatDigits(existing.creditLimit.toString())
          : '';
      _billingDayController.text =
          existing.billingDay != null ? existing.billingDay.toString() : '25';
      _dueDayController.text =
          existing.dueDay != null ? existing.dueDay.toString() : '10';
      _kind = existing.kind;
      _iconKey = existing.iconKey;
      _colorHex = existing.colorHex;
      _isHidden = existing.isHidden;
      if (existing.isPaylater) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadExistingOpeningBalances(existing.id);
        });
      }
    } else {
      _kind = CardType.bank;
      _iconKey = _kind.defaultIconKey;
      _colorHex = cardColorChoices.first;
      _balanceController.text = '0';
      _billingDayController.text = '25';
      _dueDayController.text = '10';
    }
    _nameController.addListener(_onFieldChanged);
    _balanceController.addListener(_onFieldChanged);
    _creditLimitController.addListener(_onFieldChanged);
  }

  bool _openingBalancesLoaded = false;
  final Map<(int, int), ({int amount, int principal, int interest})>
      _loadedOpeningSplits = {};

  Future<void> _loadExistingOpeningBalances(int cardId) async {
    if (_loadedOpeningBalances) return;
    _loadedOpeningBalances = true;
    final rows = await ref
        .read(paylaterRepositoryProvider)
        .getOpeningBalancesForCard(cardId);
    if (!mounted) return;
    setState(() {
      for (final d in _openingBalances) {
        d.dispose();
      }
      _openingBalances.clear();
      _loadedOpeningSplits.clear();
      for (final r in rows) {
        _loadedOpeningSplits[(r.billingYear, r.billingMonth)] = (
          amount: r.amount,
          principal: r.principalAmount,
          interest: r.interestFeeAmount,
        );
        final draft = _OpeningBalanceDraft(
          year: r.billingYear,
          month: r.billingMonth,
          initialAmountText: RupiahInputFormatter.formatDigits(
            r.amount.toString(),
          ),
        );
        draft.amountController.addListener(_onFieldChanged);
        _openingBalances.add(draft);
      }
      _openingBalancesLoaded = true;
    });
  }

  void _addOpeningBalanceMonth() {
    DateTime next;
    if (_openingBalances.isEmpty) {
      final now = DateTime.now();
      next = DateTime(now.year, now.month);
    } else {
      final last = _openingBalances.last;
      next = DateTime(last.year, last.month + 1);
    }
    final draft = _OpeningBalanceDraft(
      year: next.year,
      month: next.month,
    );
    draft.amountController.addListener(_onFieldChanged);
    setState(() => _openingBalances.add(draft));
  }

  Future<void> _pickOpeningBalanceMonth(_OpeningBalanceDraft draft) async {
    final picked = await showMonthYearGridPicker(
      context,
      initialMonth: DateTime(draft.year, draft.month),
      monthsWithData: const {},
    );
    if (picked == null || !mounted) return;
    setState(() {
      draft.year = picked.year;
      draft.month = picked.month;
    });
  }

  void _removeOpeningBalanceAt(int index) {
    final removed = _openingBalances.removeAt(index);
    removed.amountController.removeListener(_onFieldChanged);
    removed.dispose();
    setState(() {});
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFieldChanged);
    _balanceController.removeListener(_onFieldChanged);
    _creditLimitController.removeListener(_onFieldChanged);
    _nameController.dispose();
    _balanceController.dispose();
    _creditLimitController.dispose();
    _remainingLimitController.dispose();
    _billingDayController.dispose();
    _dueDayController.dispose();
    for (final draft in _openingBalances) {
      draft.amountController.removeListener(_onFieldChanged);
      draft.dispose();
    }
    super.dispose();
  }

  int _parsedPreviewBalance() {
    if (_kind == CardType.paylater) {
      final raw = _creditLimitController.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (raw.isEmpty) return 0;
      return RupiahInputFormatter.parse(raw) ?? 0;
    }
    final raw = _balanceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (raw.isEmpty) return 0;
    return RupiahInputFormatter.parse(raw) ?? 0;
  }

  int _parsedOpeningTotal() {
    var total = 0;
    for (final d in _openingBalances) {
      total += d.parsedAmount;
    }
    return total;
  }

  void _applyPreset(_WalletPreset preset) {
    _nameController.text = preset.name;
    setState(() {
      _kind = preset.kind;
      _iconKey = preset.iconKey;
      _colorHex = preset.colorHex;
      _errorMessage = null;
    });
  }

  Future<void> _save() async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final isPaylater = _kind == CardType.paylater;
    final rawBalance = _balanceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final initialBalance =
        rawBalance.isEmpty ? 0 : RupiahInputFormatter.parse(rawBalance);
    if (!isPaylater && (initialBalance == null || initialBalance < 0)) {
      setState(
        () => _errorMessage = isEn
            ? 'Starting balance is not valid.'
            : 'Saldo awal tidak valid ya.',
      );
      return;
    }

    int creditLimit = 0;
    int? billingDay;
    int? dueDay;
    final openingInputs = <PaylaterOpeningBalanceInput>[];

    if (isPaylater) {
      final rawLimit =
          _creditLimitController.text.replaceAll(RegExp(r'[^0-9]'), '');
      creditLimit =
          rawLimit.isEmpty ? 0 : (RupiahInputFormatter.parse(rawLimit) ?? 0);
      billingDay = int.tryParse(_billingDayController.text.trim());
      dueDay = int.tryParse(_dueDayController.text.trim());

      // Merge duplicate (year, month) rows deterministically so each cycle
      // holds one clean opening balance entry.
      final byCycle = <(int, int), int>{};
      for (final d in _openingBalances) {
        final amt = d.parsedAmount;
        if (amt <= 0) continue;
        final key = (d.year, d.month);
        byCycle[key] = (byCycle[key] ?? 0) + amt;
      }
      final rawInputs = byCycle.entries
          .map(
            (entry) => PaylaterOpeningBalanceInput(
              billingYear: entry.key.$1,
              billingMonth: entry.key.$2,
              amount: entry.value,
            ),
          )
          .toList()
        ..sort((a, b) => (a.billingYear * 100 + a.billingMonth)
            .compareTo(b.billingYear * 100 + b.billingMonth));

      final rawRemaining = _remainingLimitController.text
          .replaceAll(RegExp(r'[^0-9]'), '');
      final remainingLimit = rawRemaining.isEmpty
          ? null
          : RupiahInputFormatter.parse(rawRemaining);

      if (remainingLimit == null && _loadedOpeningSplits.isNotEmpty) {
        // Preserve existing principal/interest splits for unchanged cycles
        // when the user edits card metadata without re-entering remainingLimit.
        for (final item in rawInputs) {
          final prev =
              _loadedOpeningSplits[(item.billingYear, item.billingMonth)];
          if (prev != null && prev.amount == item.amount) {
            openingInputs.add(
              PaylaterOpeningBalanceInput(
                billingYear: item.billingYear,
                billingMonth: item.billingMonth,
                amount: item.amount,
                principalAmount: prev.principal,
                interestFeeAmount: prev.interest,
              ),
            );
          } else {
            openingInputs.add(item);
          }
        }
      } else {
        openingInputs.addAll(
          PaylaterBillingCalculator.allocateOpeningBalances(
            creditLimit: creditLimit,
            remainingLimit: remainingLimit,
            items: rawInputs,
          ),
        );
      }
    }

    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    try {
      final savedId = await ref.read(saveCardUseCaseProvider).call(
            id: widget.existing?.id,
            name: _nameController.text,
            kind: _kind,
            initialBalance: isPaylater ? 0 : (initialBalance ?? 0),
            creditLimit: creditLimit,
            billingDay: billingDay,
            dueDay: dueDay,
            colorHex: _colorHex,
            iconKey: _iconKey,
            isHidden: _isHidden,
          );
      final canWriteOpeningBalances =
          widget.existing == null || !widget.existing!.isPaylater || _openingBalancesLoaded;
      if (isPaylater && canWriteOpeningBalances) {
        await ref.read(paylaterRepositoryProvider).replaceOpeningBalances(
              cardId: savedId,
              items: openingInputs,
            );
      }
      if (mounted) Navigator.of(context).pop();
    } on CardFailure catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(
      userProfileProvider.select((p) => p.language == AppLanguage.en),
    );
    final isEditing = widget.existing != null;
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);
    final previewName = _nameController.text.trim();

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEditing
                ? (isEn ? 'Edit card' : 'Edit kartu')
                : (isEn ? 'Add card' : 'Tambah kartu'),
            subtitle: isEn
                ? 'Manage your wallet, bank account, or savings'
                : 'Atur dompet, rekening, atau tabunganmu',
            showBack: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardLivePreview(
                    name: previewName.isEmpty
                        ? (isEn ? 'Wallet name' : 'Nama dompet')
                        : previewName,
                    kind: _kind,
                    iconKey: _iconKey,
                    colorHex: _colorHex,
                    balance: _parsedPreviewBalance(),
                    isHidden: _isHidden,
                    isEn: isEn,
                  ),
                  if (!isEditing) ...[
                    const SizedBox(height: 16),
                    Text(
                      isEn ? 'Quick presets' : 'Preset cepat',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < _quickPresets.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            MihuuChip(
                              label: _quickPresets[i].name,
                              icon: cardIconFromKey(_quickPresets[i].iconKey),
                              selected: _nameController.text.trim() ==
                                  _quickPresets[i].name,
                              onTap: () => _applyPreset(_quickPresets[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  MihuuTextField(
                    controller: _nameController,
                    label: isEn ? 'Card name' : 'Nama kartu',
                    hint: isEn
                        ? 'e.g. BCA, GoPay, Emergency Fund'
                        : 'Mis. BCA, GoPay, Dana Darurat',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Card type' : 'Jenis kartu',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CardType.values.map((kind) {
                      return MihuuChip(
                        label: kind.label,
                        icon: cardIconFromKey(kind.defaultIconKey),
                        selected: _kind == kind,
                        onTap: () {
                          setState(() {
                            _kind = kind;
                            if (!isEditing) {
                              _iconKey = kind.defaultIconKey;
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  if (_kind == CardType.paylater) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 6),
                      child: Text(
                        isEn ? 'Credit limit' : 'Limit kredit',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ds.cardBackground.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: ds.cardBorder.withValues(alpha: 0.62),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Rp ',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _creditLimitController,
                              keyboardType: TextInputType.number,
                              inputFormatters: const [RupiahInputFormatter()],
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              decoration: const InputDecoration(
                                hintText: '5.000.000',
                                isDense: true,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: MihuuTextField(
                            controller: _billingDayController,
                            label: isEn
                                ? 'Billing day (1-31)'
                                : 'Tanggal cetak (1-31)',
                            hint: '25',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: MihuuTextField(
                            controller: _dueDayController,
                            label: isEn
                                ? 'Due day (1-31)'
                                : 'Jatuh tempo (1-31)',
                            hint: '10',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: ds.cardBackground.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: ds.cardBorder.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isEn
                                      ? 'Current unpaid bills (optional)'
                                      : 'Tagihan berjalan (opsional)',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (_openingBalances.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ds.expenseSurface,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    CurrencyFormatter.format(
                                      _parsedOpeningTotal(),
                                    ),
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: ds.expenseColor,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Add only unpaid bills. Counted as debt, not monthly expense.'
                                : 'Isi sisa tagihan yang belum lunas saja. Masuk ke daftar utang & tidak dihitung sebagai pengeluaran.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          if (_openingBalances.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            for (var i = 0; i < _openingBalances.length; i++) ...[
                              if (i > 0) const SizedBox(height: 8),
                              _OpeningBalanceRow(
                                draft: _openingBalances[i],
                                onPickMonth: () => _pickOpeningBalanceMonth(
                                  _openingBalances[i],
                                ),
                                onRemove: () => _removeOpeningBalanceAt(i),
                              ),
                            ],
                          ],
                          const SizedBox(height: 12),
                          MihuuButton(
                            label: isEn ? 'Add Month' : 'Tambah Bulan',
                            icon: LucideIcons.plus,
                            variant: MihuuButtonVariant.soft,
                            height: 40,
                            onPressed: _addOpeningBalanceMonth,
                          ),
                          if (_openingBalances.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              isEn
                                  ? 'Current remaining limit (optional)'
                                  : 'Sisa limit saat ini (opsional)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: ds.cardBackground,
                                borderRadius: BorderRadius.circular(radius),
                                border: Border.all(
                                  color: ds.cardBorder.withValues(alpha: 0.7),
                                  width: ds.borderWidth,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'Rp ',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: _remainingLimitController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: const [
                                        RupiahInputFormatter(),
                                      ],
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        filled: false,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        hintText: '0',
                                        hintStyle: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant
                                              .withValues(alpha: 0.5),
                                          fontWeight: FontWeight.w600,
                                        ),
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isEn
                                  ? 'Match your PayLater app to auto-split principal & interest.'
                                  : 'Isi sesuai sisa limit di aplikasi PayLater untuk pisah pokok & bunga otomatis.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 6),
                      child: Text(
                        isEn ? 'Starting balance' : 'Saldo awal',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ds.cardBackground.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: ds.cardBorder.withValues(alpha: 0.62),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Rp ',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _balanceController,
                              keyboardType: TextInputType.number,
                              inputFormatters: const [RupiahInputFormatter()],
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              decoration: const InputDecoration(
                                hintText: '0',
                                isDense: true,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Card icon' : 'Ikon kartu',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: cardIconChoices.map((choice) {
                      return MihuuChip(
                        label: choice.label,
                        icon: cardIconFromKey(choice.key),
                        selected: _iconKey == choice.key,
                        onTap: () => setState(() => _iconKey = choice.key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Accent color' : 'Warna aksen',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: cardColorChoices.map((hex) {
                      final color = Color(hex);
                      final selected = _colorHex == hex;
                      return MihuuPressable(
                        onTap: () => setState(() => _colorHex = hex),
                        pressedScale: 0.9,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? theme.colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: selected
                              ? const Icon(
                                  LucideIcons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _errorMessage!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  MihuuPressable(
                    onTap: () => setState(() => _isHidden = !_isHidden),
                    pressedScale: 0.99,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _isHidden
                            ? theme.colorScheme.primary.withValues(alpha: 0.1)
                            : ds.cardBackground.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: _isHidden
                              ? theme.colorScheme.primary.withValues(alpha: 0.45)
                              : ds.cardBorder.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isHidden ? LucideIcons.eyeOff : LucideIcons.eye,
                            size: 20,
                            color: _isHidden
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn
                                      ? 'Hidden Stash Wallet'
                                      : 'Dompet Tersembunyi (Hidden Stash)',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isEn
                                      ? 'Balance is excluded from the main Total Balance on Home.'
                                      : 'Saldo tidak dijumlahkan ke Total Saldo utama di Beranda.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _isHidden
                                ? LucideIcons.squareCheck
                                : LucideIcons.square,
                            size: 20,
                            color: _isHidden
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  MihuuButton(
                    label: isEditing
                        ? (isEn ? 'Save changes' : 'Simpan perubahan')
                        : (isEn ? 'Add card' : 'Tambah kartu'),
                    expand: true,
                    height: 50,
                    onPressed: _isSaving ? null : _save,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardLivePreview extends StatelessWidget {
  const _CardLivePreview({
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorHex,
    required this.balance,
    required this.isHidden,
    required this.isEn,
  });

  final String name;
  final CardType kind;
  final String iconKey;
  final int colorHex;
  final int balance;
  final bool isHidden;
  final bool isEn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Color(colorHex);

    return WalletCardSurface(
      accentColor: accent,
      isHidden: isHidden,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  cardIconFromKey(iconKey),
                  color: Colors.white,
                  size: 19,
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
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isHidden) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.eyeOff,
                                  size: 10,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  isEn ? 'Hidden' : 'Tersembunyi',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      kind.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.76),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isEn ? 'Preview' : 'Pratinjau',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            kind == CardType.paylater
                ? (isEn ? 'Credit limit' : 'Limit kredit')
                : (isEn ? 'Starting balance' : 'Saldo awal'),
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.74),
            ),
          ),
          const SizedBox(height: 2),
          SafeCurrencyText(
            CurrencyFormatter.format(balance),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpeningBalanceRow extends StatelessWidget {
  const _OpeningBalanceRow({
    required this.draft,
    required this.onPickMonth,
    required this.onRemove,
  });

  final _OpeningBalanceDraft draft;
  final VoidCallback onPickMonth;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final label = DateFormat('MMM yyyy', 'id_ID')
        .format(DateTime(draft.year, draft.month));
    final radius = (ds.buttonRadius * 0.85).clamp(10.0, 14.0);

    return Row(
      children: [
        MihuuPressable(
          onTap: onPickMonth,
          pressedScale: 0.96,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: ds.cardBorder.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.calendar,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: ds.cardBackground,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: ds.cardBorder.withValues(alpha: 0.68),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Rp ',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: draft.amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [RupiahInputFormatter()],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      hintText: '0',
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        MihuuIconButton(
          icon: LucideIcons.trash2,
          tooltip: 'Hapus bulan',
          size: 36,
          iconSize: 16,
          color: ds.expenseColor,
          onPressed: onRemove,
        ),
      ],
    );
  }
}
