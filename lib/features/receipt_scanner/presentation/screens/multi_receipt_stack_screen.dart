import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/usecases/smart_transaction_classifier.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/parsed_receipt.dart';
import '../providers/receipt_scanner_providers.dart';

/// Swipeable card stack for reviewing and saving 3–5 receipt photos picked
/// together from the gallery.
class MultiReceiptStackScreen extends ConsumerStatefulWidget {
  const MultiReceiptStackScreen({super.key});

  @override
  ConsumerState<MultiReceiptStackScreen> createState() =>
      _MultiReceiptStackScreenState();
}

class _QueuedReceipt {
  _QueuedReceipt({
    required this.imagePath,
    required this.title,
    required this.amount,
    required this.note,
    required this.parsed,
  });

  final String imagePath;
  String title;
  int amount;
  String note;
  final ParsedReceipt parsed;
}

class _MultiReceiptStackScreenState
    extends ConsumerState<MultiReceiptStackScreen> {
  final List<_QueuedReceipt> _queue = [];
  bool _loading = false;
  bool _saving = false;
  int _savedCount = 0;
  int _skippedCount = 0;
  int _selectedCategoryId = 0;
  double _dragDx = 0;

  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _amountCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _syncEditorsToHead() {
    if (_queue.isEmpty) {
      _titleCtrl.clear();
      _amountCtrl.clear();
      return;
    }
    final head = _queue.first;
    _titleCtrl.text = head.title;
    _amountCtrl.text = head.amount > 0 ? head.amount.toString() : '';

    final categories =
        ref.read(categoriesByTypeProvider(TransactionKind.expense)).value ??
            const <CategoryEntity>[];
    if (categories.isNotEmpty && head.title.trim().length >= 2) {
      final now = DateTime.now();
      final history = ref
              .read(
                transactionsInRangeProvider(
                  start: now.subtract(const Duration(days: 90)),
                  end: now.add(const Duration(days: 1)),
                ),
              )
              .value ??
          const <TransactionEntity>[];
      final suggestion = SmartTransactionClassifier.suggest(
        title: head.title,
        type: TransactionKind.expense,
        categories: categories,
        history: history,
        now: now,
      );
      if (suggestion != null && suggestion.confidence >= 60) {
        _selectedCategoryId = suggestion.categoryId;
      }
    }
  }

  Future<void> _pickReceipts() async {
    if (_loading) return;
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    setState(() => _loading = true);
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: isEn ? 'Pick 3–5 Receipt Photos' : 'Pilih 3–5 Foto Struk',
        type: FileType.image,
      );
      if (files.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      final limited = files.take(5).toList(growable: false);
      final docsDir = await getApplicationDocumentsDirectory();
      final outDir = Directory('${docsDir.path}/transaction_images');
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }

      final scanner = ref.read(receiptScannerRepositoryProvider);
      final parsedList = <_QueuedReceipt>[];

      for (final file in limited) {
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) continue;
        final targetPath =
            '${outDir.path}/batch_${DateTime.now().microsecondsSinceEpoch}.jpg';
        final localFile = File(targetPath);
        await localFile.writeAsBytes(bytes, flush: true);

        ParsedReceipt parsed;
        try {
          parsed = await scanner.scanImageFile(localFile.path);
        } on Exception {
          parsed = ParsedReceipt(
            merchantName: null,
            totalAmount: null,
            occurredAt: null,
            items: const [],
            rawText: '',
            confidenceNote: isEn
                ? 'Text is not clear yet, please fill in manually.'
                : 'Teks belum terbaca jelas, silakan isi manual.',
          );
        }

        final itemSummary = parsed.items.isEmpty
            ? ''
            : isEn
            ? 'Receipt scan (${parsed.items.length} items)'
            : 'Scan struk (${parsed.items.length} item)';
        parsedList.add(
          _QueuedReceipt(
            imagePath: localFile.path,
            title: (parsed.merchantName?.trim().isNotEmpty ?? false)
                ? parsed.merchantName!.trim()
                : (isEn ? 'Receipt Purchase' : 'Belanja Struk'),
            amount: parsed.totalAmount ?? 0,
            note: itemSummary,
            parsed: parsed,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _queue
          ..clear()
          ..addAll(parsedList);
        _savedCount = 0;
        _skippedCount = 0;
        _dragDx = 0;
        _loading = false;
      });
      _syncEditorsToHead();
    } on Exception {
      if (!mounted) return;
      setState(() => _loading = false);
      showMihuuToast(
        context,
        isEn
            ? 'Receipt photo could not be opened. Try again.'
            : 'Foto struk belum bisa dibuka. Coba lagi ya.',
      );
    }
  }

  Future<void> _confirmCurrent(List<CategoryEntity> categories) async {
    if (_queue.isEmpty || _saving) return;
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final current = _queue.first;
    final title = _titleCtrl.text.trim().isEmpty
        ? current.title
        : _titleCtrl.text.trim();
    final digits = _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = int.tryParse(digits) ?? 0;

    if (amount <= 0) {
      HapticFeedback.heavyImpact();
      showMihuuToast(
        context,
        isEn
            ? 'Receipt amount must be greater than Rp0.'
            : 'Nominal struk harus lebih dari Rp0 ya.',
      );
      return;
    }
    if (categories.isEmpty) {
      showMihuuToast(
        context,
        isEn
            ? 'No expense category available yet.'
            : 'Belum ada kategori pengeluaran tersedia.',
      );
      return;
    }

    final categoryId = categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : categories.first.id;

    final cards = ref.read(cardsListProvider).value ?? const [];
    if (cards.isEmpty) {
      showMihuuToast(
        context,
        isEn
            ? 'No wallet available yet.'
            : 'Belum ada dompet tersedia.',
      );
      return;
    }
    final cardId = cards.first.id;

    setState(() => _saving = true);
    try {
      final occurredAt = current.parsed.occurredAt ?? DateTime.now();
      await ref.read(transactionRepositoryProvider).saveTransaction(
            title: title,
            amount: amount,
            type: TransactionKind.expense,
            categoryId: categoryId,
            cardId: cardId,
            occurredAt: occurredAt,
            note: current.note.isEmpty ? null : current.note,
            imagePath: current.imagePath,
          );
      try {
        await ref
            .read(budgetAlertServiceProvider)
            .evaluateAndNotifyForExpense(
              occurredAt: occurredAt,
              affectedCategoryIds: {categoryId},
            );
      } on Exception catch (_) {
        // Budget alerts must never block saving a transaction.
      }
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _queue.removeAt(0);
        _savedCount++;
        _dragDx = 0;
        _saving = false;
      });
      _syncEditorsToHead();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      showMihuuToast(
        context,
        isEn
            ? 'Failed to save this receipt. Try again.'
            : 'Gagal menyimpan struk ini. Coba lagi ya.',
      );
    }
  }

  void _skipCurrent() {
    if (_queue.isEmpty || _saving) return;
    HapticFeedback.selectionClick();
    setState(() {
      _queue.removeAt(0);
      _skippedCount++;
      _dragDx = 0;
    });
    _syncEditorsToHead();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final categories =
        ref.watch(categoriesByTypeProvider(TransactionKind.expense)).value ??
            const <CategoryEntity>[];
    if (_selectedCategoryId == 0 && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }
    final total = _queue.length + _savedCount + _skippedCount;
    final bottomPad = MediaQuery.viewPaddingOf(context).bottom + 20;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: MihuuThemedScaffold(
        body: Column(
          children: [
            MihuuHeader(
              title: isEn ? 'Receipt Queue' : 'Antrean Struk',
              subtitle: _queue.isEmpty
                  ? (isEn
                        ? 'Pick up to 5 receipts for quick review'
                        : 'Pilih hingga 5 struk untuk ditinjau cepat')
                  : (isEn
                        ? 'Receipt ${_savedCount + _skippedCount + 1} of $total'
                        : 'Struk ${_savedCount + _skippedCount + 1} dari $total'),
              showBack: true,
              trailing: MihuuIconButton(
                icon: LucideIcons.images,
                tooltip: isEn ? 'Pick receipt photos' : 'Pilih foto struk',
                size: 40,
                iconSize: 18,
                onPressed: _loading ? null : _pickReceipts,
              ),
            ),
            Expanded(
              child: _loading
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const MihuuLoader(),
                          const SizedBox(height: 14),
                          Text(
                            isEn
                                ? 'Reading all receipt photos...'
                                : 'Membaca semua foto struk...',
                          ),
                        ],
                      ),
                    )
                  : _queue.isEmpty
                      ? _EmptyQueueView(
                          savedCount: _savedCount,
                          skippedCount: _skippedCount,
                          isEn: isEn,
                          onPick: _pickReceipts,
                        )
                      : SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  if (_queue.length > 1)
                                    Transform.translate(
                                      offset: const Offset(0, 12),
                                      child: Transform.scale(
                                        scale: 0.95,
                                        child: Opacity(
                                          opacity: 0.55,
                                          child: MihuuSurfaceCard(
                                            padding: const EdgeInsets.all(18),
                                            child: SizedBox(
                                              height: 300,
                                              width: double.infinity,
                                              child: Center(
                                                child: Text(
                                                  _queue[1].title,
                                                  style: theme
                                                      .textTheme.titleMedium,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  GestureDetector(
                                    onHorizontalDragUpdate: (d) {
                                      setState(() => _dragDx += d.delta.dx);
                                    },
                                    onHorizontalDragEnd: (_) {
                                      if (_dragDx > 95) {
                                        _confirmCurrent(categories);
                                      } else if (_dragDx < -95) {
                                        _skipCurrent();
                                      } else {
                                        setState(() => _dragDx = 0);
                                      }
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      curve: Curves.easeOutCubic,
                                      transform: Matrix4.identity()
                                        ..translateByDouble(_dragDx, 0, 0, 1)
                                        ..rotateZ(_dragDx * 0.0007),
                                      child: MihuuSurfaceCard(
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              child: Image.file(
                                                File(_queue.first.imagePath),
                                                height: 180,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            if (_queue.first.parsed.items
                                                .isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 10,
                                                ),
                                                child: Text(
                                                  isEn
                                                      ? 'Detected ${_queue.first.parsed.items.length} items · '
                                                            '${CurrencyFormatter.format(_queue.first.amount)}'
                                                      : 'Terdeteksi ${_queue.first.parsed.items.length} item · '
                                                            '${CurrencyFormatter.format(_queue.first.amount)}',
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: ds.expenseColor,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            MihuuTextField(
                                              controller: _titleCtrl,
                                              label: isEn
                                                  ? 'Merchant / Title'
                                                  : 'Merchant / Judul',
                                              hint: isEn
                                                  ? 'e.g. Indomaret'
                                                  : 'Contoh Indomaret',
                                            ),
                                            const SizedBox(height: 12),
                                            MihuuTextField(
                                              controller: _amountCtrl,
                                              label: isEn
                                                  ? 'Total Amount (Rupiah)'
                                                  : 'Total Nominal (Rupiah)',
                                              hint: isEn
                                                  ? 'e.g. 45.000'
                                                  : 'Contoh 45.000',
                                              keyboardType: TextInputType.number,
                                              inputFormatters: const [
                                                RupiahInputFormatter(),
                                              ],
                                            ),
                                            if (categories.isNotEmpty) ...[
                                              const SizedBox(height: 12),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                  for (final cat in categories
                                                      .take(6))
                                                    MihuuChip(
                                                      label: cat.name,
                                                      selected:
                                                          _selectedCategoryId ==
                                                              cat.id,
                                                      onTap: () => setState(
                                                        () =>
                                                            _selectedCategoryId =
                                                                cat.id,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                isEn
                                    ? 'Swipe right to save · Swipe left to skip'
                                    : 'Geser kanan untuk simpan · Geser kiri untuk lewati',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: MihuuButton(
                                      label: isEn ? 'Skip' : 'Lewati',
                                      icon: LucideIcons.x,
                                      variant: MihuuButtonVariant.secondary,
                                      onPressed: _saving ? null : _skipCurrent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: MihuuButton(
                                      label: _saving
                                          ? (isEn
                                                ? 'Saving...'
                                                : 'Menyimpan...')
                                          : (isEn
                                                ? 'Save & Next'
                                                : 'Simpan & Lanjut'),
                                      icon: LucideIcons.check,
                                      onPressed: _saving
                                          ? null
                                          : () => _confirmCurrent(categories),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyQueueView extends StatelessWidget {
  const _EmptyQueueView({
    required this.savedCount,
    required this.skippedCount,
    required this.isEn,
    required this.onPick,
  });

  final int savedCount;
  final int skippedCount;
  final bool isEn;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finishedAny = savedCount > 0 || skippedCount > 0;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                finishedAny ? LucideIcons.circleCheck : LucideIcons.layers,
                size: 42,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                finishedAny
                    ? (isEn
                          ? 'All receipts reviewed!'
                          : 'Semua struk selesai ditinjau!')
                    : (isEn
                          ? 'Review multiple receipts at once'
                          : 'Tinjau banyak struk sekaligus'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                finishedAny
                    ? (isEn
                          ? '$savedCount saved, $skippedCount skipped. Your finances look neater!'
                          : '$savedCount disimpan, $skippedCount dilewati. Keuangan makin rapi!')
                    : (isEn
                          ? 'Pick 3–5 receipt photos from the gallery and save them one by one with swipe cards.'
                          : 'Pilih 3–5 foto struk dari galeri lalu simpan satu per satu dengan kartu geser.'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              MihuuButton(
                label: finishedAny
                    ? (isEn ? 'Pick Receipts Again' : 'Pilih Struk Lagi')
                    : (isEn ? 'Pick Receipt Photos' : 'Pilih Foto Struk'),
                icon: LucideIcons.images,
                expand: true,
                onPressed: onPick,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
