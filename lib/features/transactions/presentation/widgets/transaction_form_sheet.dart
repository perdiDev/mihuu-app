import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_theme.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../providers/transaction_providers.dart';
import 'category_icon_helper.dart';

Future<void> showTransactionFormSheet(
  BuildContext context, {
  TransactionEntity? existing,
  String? initialTitle,
  int? initialAmount,
  DateTime? initialOccurredAt,
  String? initialNote,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: MihuuTheme.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => TransactionFormSheet(
      existing: existing,
      initialTitle: initialTitle,
      initialAmount: initialAmount,
      initialOccurredAt: initialOccurredAt,
      initialNote: initialNote,
    ),
  );
}

class TransactionFormSheet extends ConsumerStatefulWidget {
  const TransactionFormSheet({
    super.key,
    this.existing,
    this.initialTitle,
    this.initialAmount,
    this.initialOccurredAt,
    this.initialNote,
  });

  final TransactionEntity? existing;
  final String? initialTitle;
  final int? initialAmount;
  final DateTime? initialOccurredAt;
  final String? initialNote;

  @override
  ConsumerState<TransactionFormSheet> createState() =>
      _TransactionFormSheetState();
}

class _TransactionFormSheetState extends ConsumerState<TransactionFormSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late TransactionKind _type;
  int? _selectedCategoryId;
  late DateTime _occurredAt;
  String? _errorMessage;
  bool _isSaving = false;

  static final _thousandsFormat = NumberFormat.decimalPattern('id_ID');
  static final _dateFormat = DateFormat('d MMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _type = existing.type;
      _selectedCategoryId = existing.categoryId;
      _occurredAt = existing.occurredAt;
      _titleController.text = existing.title;
      _amountController.text = _thousandsFormat.format(existing.amount);
      _noteController.text = existing.note ?? '';
    } else {
      _type = TransactionKind.expense;
      _occurredAt = widget.initialOccurredAt ?? DateTime.now();
      if (widget.initialTitle != null) {
        _titleController.text = widget.initialTitle!;
      }
      if (widget.initialAmount != null && widget.initialAmount! > 0) {
        _amountController.text = _thousandsFormat.format(widget.initialAmount);
      }
      if (widget.initialNote != null) {
        _noteController.text = widget.initialNote!;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int _parseAmount() {
    final digitsOnly = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      helpText: 'Pilih tanggal transaksi',
    );
    if (picked != null && mounted) {
      setState(() => _occurredAt = picked);
    }
  }

  Future<void> _save() async {
    final amount = _parseAmount();
    if (amount <= 0) {
      setState(() => _errorMessage = 'Nominal harus lebih dari Rp0 ya.');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    try {
      await ref.read(saveTransactionUseCaseProvider).call(
            id: widget.existing?.id,
            title: _titleController.text,
            amount: amount,
            type: _type,
            categoryId: _selectedCategoryId ?? 0,
            occurredAt: _occurredAt,
            note: _noteController.text,
          );
      if (mounted) Navigator.of(context).pop();
    } on TransactionFailure catch (e) {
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
    final colors = theme.extension<MihuuColors>() ?? MihuuColors.light;
    final categoriesAsync = ref.watch(categoriesByTypeProvider(_type));
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? 'Edit transaksi' : 'Catat transaksi',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<TransactionKind>(
              segments: const [
                ButtonSegment(
                  value: TransactionKind.expense,
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_upward_rounded, size: 18),
                ),
                ButtonSegment(
                  value: TransactionKind.income,
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.arrow_downward_rounded, size: 18),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) {
                setState(() {
                  _type = selection.first;
                  _selectedCategoryId = null;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _ThousandsSeparatorFormatter(),
              ],
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: _type == TransactionKind.income
                    ? colors.income
                    : colors.expense,
              ),
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                hintText: '25.000',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul',
                hintText: 'Mis. Kopi susu, Gaji bulanan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Kategori',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              ),
              error: (_, _) => const Text('Gagal memuat kategori.'),
              data: (categories) {
                if (categories.isNotEmpty &&
                    (_selectedCategoryId == null ||
                        !categories.any((c) => c.id == _selectedCategoryId))) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _selectedCategoryId == null) {
                      setState(() => _selectedCategoryId = categories.first.id);
                    }
                  });
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((category) {
                    final selected = category.id == _selectedCategoryId;
                    final chipColor = Color(category.colorHex);
                    return ChoiceChip(
                      selected: selected,
                      avatar: Icon(
                        categoryIconFromKey(category.iconKey),
                        size: 16,
                        color: theme.colorScheme.onSurface,
                      ),
                      label: Text(category.name),
                      selectedColor: chipColor.withValues(alpha: 0.55),
                      backgroundColor: chipColor.withValues(alpha: 0.18),
                      side: BorderSide(
                        color: selected
                            ? theme.colorScheme.onSurface.withValues(alpha: 0.35)
                            : colors.warmBorder,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategoryId = category.id);
                      },
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text('Tanggal: ${_dateFormat.format(_occurredAt)}'),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Tambahkan detail kalau perlu',
                border: OutlineInputBorder(),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(isEditing ? 'Simpan perubahan' : 'Simpan transaksi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  static final _format = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue();
    }
    final number = int.tryParse(digits);
    if (number == null) return oldValue;
    final formatted = _format.format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
