import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/detent_budget_slider.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../providers/budget_providers.dart';

Future<void> showBudgetFormSheet(
  BuildContext context, {
  required int year,
  required int month,
  BudgetEntity? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BudgetFormSheet(
      year: year,
      month: month,
      existing: existing,
    ),
  );
}

class _BudgetFormSheet extends ConsumerStatefulWidget {
  const _BudgetFormSheet({
    required this.year,
    required this.month,
    this.existing,
  });

  final int year;
  final int month;
  final BudgetEntity? existing;

  @override
  ConsumerState<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<_BudgetFormSheet> {
  static const _quickPresets = [100000, 250000, 500000, 1000000, 2000000];

  late final TextEditingController _amountController;
  int? _selectedCategoryId;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.existing?.categoryId;
    _amountController = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.limitAmount.toString()
          : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int _parseAmount() {
    final digits = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final categoriesAsync = ref.watch(
      categoriesByTypeProvider(TransactionKind.expense),
    );
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  child: Text(
                    isEditing ? 'Ubah Budget' : 'Atur Budget Baru',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: 'Tutup',
                  size: 36,
                  iconSize: 18,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Kategori Pengeluaran',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: MihuuLoader(size: 20)),
              ),
              error: (_, _) => Text(
                'Kategori belum bisa dimuat.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ds.expenseColor,
                ),
              ),
              data: (categories) {
                final activeId = _selectedCategoryId ??
                    (categories.isNotEmpty ? categories.first.id : null);
                if (_selectedCategoryId == null && activeId != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _selectedCategoryId == null) {
                      setState(() => _selectedCategoryId = activeId);
                    }
                  });
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in categories)
                      MihuuChip(
                        label: category.name,
                        selected: activeId == category.id,
                        onTap: isEditing
                            ? () {}
                            : () => setState(() {
                                  _selectedCategoryId = category.id;
                                  _errorText = null;
                                }),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Batas Bulanan (Rp)',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _errorText != null
                      ? ds.expenseColor
                      : ds.cardBorder.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Rp',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: const InputDecoration(
                        hintText: '500000',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      onChanged: (_) {
                        setState(() {
                          if (_errorText != null) _errorText = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            DetentBudgetSlider(
              value: _parseAmount() == 0 ? 500000 : _parseAmount(),
              min: 50000,
              max: 5000000,
              step: 50000,
              onChanged: (snapped) => setState(() {
                _amountController.text = snapped.toString();
                _errorText = null;
              }),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _quickPresets)
                  MihuuChip(
                    label: CurrencyFormatter.format(preset),
                    selected: _parseAmount() == preset,
                    onTap: () => setState(() {
                      _amountController.text = preset.toString();
                      _errorText = null;
                    }),
                  ),
              ],
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ds.expenseColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 22),
            MihuuButton(
              label: _saving ? 'Menyimpan...' : 'Simpan Budget',
              icon: LucideIcons.check,
              expand: true,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final categoryId = _selectedCategoryId;
    final amount = _parseAmount();

    if (categoryId == null) {
      setState(() => _errorText = 'Pilih kategori dulu ya.');
      return;
    }
    if (amount <= 0) {
      setState(() => _errorText = 'Masukkan nominal budget lebih dari Rp0.');
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      await ref.read(saveBudgetUseCaseProvider)(
        categoryId: categoryId,
        year: widget.year,
        month: widget.month,
        limitAmount: amount,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMihuuToast(context, 'Budget bulanan tersimpan.');
    } on BudgetFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = e.message;
      });
    }
  }
}
