import 'dart:convert';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/detent_budget_slider.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../categories/presentation/widgets/category_form_sheet.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../providers/budget_color_provider.dart';
import '../providers/budget_metadata_provider.dart';
import '../providers/budget_providers.dart';

enum _BudgetPeriodKind {
  daily('daily', 'Harian'),
  monthly('monthly', 'Bulanan'),
  yearly('yearly', 'Tahunan'),
  customDays('custom_days', 'Custom');

  const _BudgetPeriodKind(this.key, this.label);
  final String key;
  final String label;

  static _BudgetPeriodKind fromKey(String? key) {
    for (final value in values) {
      if (value.key == key) return value;
    }
    return _BudgetPeriodKind.monthly;
  }
}

class BudgetFormRouteArgs {
  const BudgetFormRouteArgs({
    required this.year,
    required this.month,
    this.existing,
  });

  final int year;
  final int month;
  final BudgetEntity? existing;
}

class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({
    super.key,
    required this.year,
    required this.month,
    this.existing,
  });

  final int year;
  final int month;
  final BudgetEntity? existing;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  static const _quickPresets = [100000, 250000, 500000, 1000000, 2000000];
  static const _kPeriodPrefix = 'mihuu_budget_period_v1_';
  static final _dateFormat = DateFormat('d MMM yyyy', 'id_ID');
  static final _monthFormat = DateFormat('MMMM yyyy', 'id_ID');

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _amountController;
  late final TextEditingController _customDaysController;

  final Set<int> _selectedCategoryIds = {};
  String _selectedIconKey = 'wallet';
  int? _selectedColorHex;
  _BudgetPeriodKind _periodKind = _BudgetPeriodKind.monthly;
  bool _useCustomRange = false;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    String initialTitle = existing?.category.name ?? '';
    String initialNote = '';
    String initialIconKey = existing?.category.iconKey ?? 'restaurant';
    var initialAmount = existing?.limitAmount;
    var initialCustomDays = 7;

    if (existing != null) {
      _selectedCategoryIds.add(existing.categoryId);
      _selectedColorHex = ref.read(budgetColorProvider)[existing.categoryId];

      final meta = ref.read(budgetMetadataProvider)[existing.categoryId];
      if (meta != null) {
        initialTitle = meta.title;
        initialNote = meta.note ?? '';
        if (meta.iconKey != null && meta.iconKey!.isNotEmpty) {
          initialIconKey = meta.iconKey!;
        }
        if (meta.categoryIds.isNotEmpty) {
          _selectedCategoryIds
            ..clear()
            ..addAll(meta.categoryIds);
        }
      }

      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString('$_kPeriodPrefix${existing.categoryId}');
      if (raw != null && raw.isNotEmpty) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          _periodKind = _BudgetPeriodKind.fromKey(map['kind'] as String?);
          final storedDays = map['days'] as int?;
          if (storedDays != null && storedDays > 0) {
            initialCustomDays = storedDays;
          }
          final storedAmount = map['amount'] as int?;
          if (storedAmount != null && storedAmount > 0) {
            initialAmount = storedAmount;
          }
          final useRange = map['useRange'] as bool?;
          if (useRange == true) {
            _useCustomRange = true;
            _rangeStart =
                DateTime.tryParse(map['start'] as String? ?? '');
            _rangeEnd = DateTime.tryParse(map['end'] as String? ?? '');
          }
        } catch (_) {
          // Ignore malformed entry.
        }
      }
    }

    _selectedIconKey = initialIconKey;
    _titleController = TextEditingController(text: initialTitle);
    _noteController = TextEditingController(text: initialNote);
    _amountController = TextEditingController(
      text: initialAmount != null && initialAmount > 0
          ? RupiahInputFormatter.formatDigits(initialAmount.toString())
          : '',
    );
    _customDaysController = TextEditingController(
      text: initialCustomDays.toString(),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _amountController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  int _parseAmount() => RupiahInputFormatter.parse(_amountController.text) ?? 0;

  Future<void> _openCustomColorPicker() async {
    final initial = _selectedColorHex != null
        ? Color(_selectedColorHex!)
        : Theme.of(context).colorScheme.primary;
    Color picked = initial;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Pilih Warna Kustom'),
          content: SingleChildScrollView(
            child: ColorPicker(
              color: picked,
              onColorChanged: (color) => picked = color,
              width: 36,
              height: 36,
              borderRadius: 10,
              spacing: 6,
              runSpacing: 6,
              heading: const Text('Roda Warna & Kode Hex'),
              subheading: const Text('Geser untuk memilih gradasi'),
              pickersEnabled: const <ColorPickerType, bool>{
                ColorPickerType.both: false,
                ColorPickerType.primary: true,
                ColorPickerType.accent: false,
                ColorPickerType.wheel: true,
              },
              showColorCode: true,
              colorCodeHasColor: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Pakai Warna'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _selectedColorHex = picked.toARGB32();
      });
    }
  }

  Future<void> _pickRangeDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_rangeStart ?? DateTime(widget.year, widget.month, 1))
        : (_rangeEnd ?? _rangeStart ?? now);
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _rangeStart = picked;
        if (_rangeEnd != null && _rangeEnd!.isBefore(picked)) {
          _rangeEnd = picked;
        }
      } else {
        _rangeEnd = picked;
        if (_rangeStart != null && picked.isBefore(_rangeStart!)) {
          _rangeStart = picked;
        }
      }
      _errorText = null;
    });
  }

  int _computeMonthlyLimit(int inputAmount) {
    final daysInMonth = DateUtils.getDaysInMonth(widget.year, widget.month);
    if (_useCustomRange && _rangeStart != null && _rangeEnd != null) {
      final rangeDays = _rangeEnd!.difference(_rangeStart!).inDays + 1;
      if (rangeDays > 0) {
        return ((inputAmount * daysInMonth) / rangeDays).round();
      }
    }
    return switch (_periodKind) {
      _BudgetPeriodKind.daily => inputAmount * daysInMonth,
      _BudgetPeriodKind.monthly => inputAmount,
      _BudgetPeriodKind.yearly => (inputAmount / 12).round(),
      _BudgetPeriodKind.customDays => () {
          final days = int.tryParse(_customDaysController.text.trim()) ?? 0;
          if (days <= 0) return inputAmount;
          return ((inputAmount * daysInMonth) / days).round();
        }(),
    };
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Judul budget wajib diisi ya.');
      return;
    }
    if (_selectedCategoryIds.isEmpty) {
      setState(() => _errorText = 'Pilih minimal 1 kategori dulu ya.');
      return;
    }
    final inputAmount = _parseAmount();
    if (inputAmount <= 0) {
      setState(() => _errorText = 'Nominal budget harus lebih dari 0.');
      return;
    }
    if (_periodKind == _BudgetPeriodKind.customDays && !_useCustomRange) {
      final days = int.tryParse(_customDaysController.text.trim()) ?? 0;
      if (days <= 0) {
        setState(() => _errorText = 'Jumlah hari custom minimal 1.');
        return;
      }
    }
    if (_useCustomRange && (_rangeStart == null || _rangeEnd == null)) {
      setState(() => _errorText = 'Pilih tanggal mulai dan selesai dulu ya.');
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      final primaryCategoryId = widget.existing?.categoryId ??
          _selectedCategoryIds.first;
      final orderedIds = [
        primaryCategoryId,
        ..._selectedCategoryIds.where((id) => id != primaryCategoryId),
      ];
      final monthlyLimit = _computeMonthlyLimit(inputAmount);

      final repo = ref.read(budgetRepositoryProvider);
      await repo.saveBudget(
        categoryId: primaryCategoryId,
        year: widget.year,
        month: widget.month,
        limitAmount: monthlyLimit,
      );

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        '$_kPeriodPrefix$primaryCategoryId',
        jsonEncode({
          'kind': _periodKind.key,
          'amount': inputAmount,
          'days': int.tryParse(_customDaysController.text.trim()) ?? 7,
          'useRange': _useCustomRange,
          'start': _rangeStart?.toIso8601String(),
          'end': _rangeEnd?.toIso8601String(),
        }),
      );

      final note = _noteController.text.trim();
      await ref.read(budgetMetadataProvider.notifier).setMetadata(
            primaryCategoryId,
            BudgetMetadata(
              title: title,
              note: note.isEmpty ? null : note,
              categoryIds: orderedIds,
              iconKey: _selectedIconKey,
            ),
          );

      await ref
          .read(budgetColorProvider.notifier)
          .setColor(primaryCategoryId, _selectedColorHex);

      if (!mounted) return;
      showMihuuToast(
        context,
        _isEditing ? 'Budget diperbarui!' : 'Budget baru disimpan!',
      );
      context.pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = 'Maaf, budget belum bisa disimpan. Coba lagi ya.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final categoriesAsync = ref.watch(
      categoriesByTypeProvider(TransactionKind.expense),
    );
    final isCustomColor = _selectedColorHex != null &&
        !kCategoryColorOptions.contains(_selectedColorHex);
    final previewColor = _selectedColorHex != null
        ? Color(_selectedColorHex!)
        : theme.colorScheme.primary;
    final mutedBg = theme.colorScheme.onSurface.withValues(alpha: 0.06);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: _isEditing ? 'Edit Budget' : 'Tambah Budget',
            subtitle: _monthFormat.format(DateTime(widget.year, widget.month)),
            leading: IconButton(
              tooltip: 'Kembali',
              onPressed: () => context.pop(),
              icon: const Icon(LucideIcons.arrowLeft),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                if (_errorText != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Judul Budget *',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Makan & Jajan Bulanan',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Catatan (opsional)',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _noteController,
                        minLines: 2,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Tulis pengingat atau target kecil...',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: previewColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              categoryIconFromKey(_selectedIconKey),
                              size: 18,
                              color: previewColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Ikon Budget',
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in kCategoryIconOptions)
                            InkWell(
                              onTap: () => setState(
                                () => _selectedIconKey = option.key,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _selectedIconKey == option.key
                                      ? previewColor.withValues(alpha: 0.22)
                                      : mutedBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedIconKey == option.key
                                        ? previewColor
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  option.icon,
                                  size: 20,
                                  color: _selectedIconKey == option.key
                                      ? previewColor
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Warna Budget',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final hex in kCategoryColorOptions)
                            GestureDetector(
                              onTap: () => setState(() {
                                _selectedColorHex =
                                    _selectedColorHex == hex ? null : hex;
                              }),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Color(hex),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _selectedColorHex == hex
                                        ? theme.colorScheme.onSurface
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: _selectedColorHex == hex
                                    ? const Icon(
                                        LucideIcons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          InkWell(
                            onTap: _openCustomColorPicker,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: isCustomColor
                                    ? Color(_selectedColorHex!)
                                    : mutedBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isCustomColor
                                      ? theme.colorScheme.onSurface
                                      : ds.cardBorder,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.palette,
                                    size: 15,
                                    color: isCustomColor
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Kustom',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: isCustomColor
                                          ? Colors.white
                                          : theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Kategori * (bisa lebih dari satu)',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      categoriesAsync.when(
                        loading: () => const Center(child: MihuuLoader()),
                        error: (_, _) => const Text(
                          'Kategori belum bisa dimuat.',
                        ),
                        data: (categories) {
                          final expenses = categories
                              .where((c) => c.type == TransactionKind.expense)
                              .toList();
                          if (expenses.isEmpty) {
                            return const Text(
                              'Belum ada kategori pengeluaran.',
                            );
                          }
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final cat in expenses)
                                _CategoryMultiChip(
                                  category: cat,
                                  selected:
                                      _selectedCategoryIds.contains(cat.id),
                                  onTap: () {
                                    setState(() {
                                      if (_selectedCategoryIds
                                          .contains(cat.id)) {
                                        _selectedCategoryIds.remove(cat.id);
                                      } else {
                                        _selectedCategoryIds.add(cat.id);
                                      }
                                      _errorText = null;
                                    });
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Batas Nominal (Rp) *',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          const RupiahInputFormatter(),
                        ],
                        onChanged: (_) => setState(() => _errorText = null),
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '500.000',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DetentBudgetSlider(
                        value: _parseAmount().clamp(0, 5000000),
                        min: 0,
                        max: 5000000,
                        step: 50000,
                        onChanged: (next) {
                          _amountController.text =
                              RupiahInputFormatter.formatDigits(
                            next.toString(),
                          );
                          setState(() => _errorText = null);
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset in _quickPresets)
                            ActionChip(
                              label: Text(CurrencyFormatter.format(preset)),
                              onPressed: () {
                                _amountController.text =
                                    RupiahInputFormatter.formatDigits(
                                  preset.toString(),
                                );
                                setState(() => _errorText = null);
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Periode Budget',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final kind in _BudgetPeriodKind.values)
                            ChoiceChip(
                              label: Text(kind.label),
                              selected: !_useCustomRange && _periodKind == kind,
                              onSelected: (_) => setState(() {
                                _periodKind = kind;
                                _useCustomRange = false;
                                _errorText = null;
                              }),
                            ),
                          ChoiceChip(
                            label: const Text('Rentang Tanggal'),
                            selected: _useCustomRange,
                            onSelected: (_) => setState(() {
                              _useCustomRange = true;
                              _errorText = null;
                            }),
                          ),
                        ],
                      ),
                      if (!_useCustomRange &&
                          _periodKind == _BudgetPeriodKind.customDays) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customDaysController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Hari',
                            hintText: '7',
                          ),
                        ),
                      ],
                      if (_useCustomRange) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickRangeDate(isStart: true),
                                icon: const Icon(LucideIcons.calendar, size: 16),
                                label: Text(
                                  _rangeStart != null
                                      ? _dateFormat.format(_rangeStart!)
                                      : 'Mulai',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickRangeDate(isStart: false),
                                icon: const Icon(LucideIcons.calendar, size: 16),
                                label: Text(
                                  _rangeEnd != null
                                      ? _dateFormat.format(_rangeEnd!)
                                      : 'Selesai',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                MihuuButton(
                  label: _saving
                      ? 'Menyimpan...'
                      : (_isEditing ? 'Simpan Perubahan' : 'Simpan Budget'),
                  icon: LucideIcons.check,
                  expand: true,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryMultiChip extends StatelessWidget {
  const _CategoryMultiChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryEntity category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorHex);
    return FilterChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        categoryIconFromKey(category.iconKey),
        size: 16,
        color: selected ? Colors.white : color,
      ),
      label: Text(category.name),
      selectedColor: color,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}
