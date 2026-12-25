import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_skeleton.dart';
import '../../../../core/widgets/mihuu_step_progress_dialog.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/usecases/smart_transaction_classifier.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/bank_statement_parser.dart';

class StatementImportScreen extends ConsumerStatefulWidget {
  const StatementImportScreen({super.key});

  @override
  ConsumerState<StatementImportScreen> createState() =>
      _StatementImportScreenState();
}

class _StatementImportScreenState extends ConsumerState<StatementImportScreen> {
  static final _dateFmtId = DateFormat('d MMM yyyy', 'id_ID');
  static final _dateFmtEn = DateFormat('d MMM yyyy', 'en_US');

  String? _fileName;
  List<ImportedTransactionDraft> _drafts = const [];
  bool _busy = false;
  int? _selectedCardId;

  Future<void> _pickFile() async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final stepNotifier = ValueNotifier<int>(0);
    var dialogShown = false;
    setState(() => _busy = true);
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: isEn ? 'Choose CSV / PDF Statement' : 'Pilih Mutasi CSV / PDF',
        type: FileType.custom,
        allowedExtensions: ['csv', 'pdf'],
      );
      if (files.isEmpty) return;
      if (mounted) {
        showMihuuStepProgressDialog(
          context,
          title: isEn ? 'Processing statement...' : 'Memproses mutasi...',
          steps: isEn
              ? const [
                  'Reading CSV/PDF file',
                  'Detecting transaction rows',
                  'Preparing ready-to-save drafts',
                ]
              : const [
                  'Membaca isi file CSV/PDF',
                  'Mendeteksi baris transaksi',
                  'Menyiapkan draf siap simpan',
                ],
          stepNotifier: stepNotifier,
        );
        dialogShown = true;
      }
      final file = files.first;
      final bytes = await file.readAsBytes();
      stepNotifier.value = 1;
      await Future<void>.delayed(const Duration(milliseconds: 160));
      final parsed = BankStatementParser.parseBytes(
        bytes: bytes,
        fileName: file.name,
      );
      final expenseCats =
          await ref.read(categoriesByTypeProvider(TransactionKind.expense).future);
      final incomeCats =
          await ref.read(categoriesByTypeProvider(TransactionKind.income).future);
      final now = DateTime.now();
      final history = await ref.read(
        transactionsInRangeProvider(
          start: now.subtract(const Duration(days: 90)),
          end: now.add(const Duration(days: 1)),
        ).future,
      ).catchError((_) => const <TransactionEntity>[]);
      final enriched = parsed.map((d) {
        final cats = d.type == TransactionKind.income ? incomeCats : expenseCats;
        final suggestion = SmartTransactionClassifier.suggest(
          title: d.title,
          type: d.type,
          categories: cats,
          history: history,
          now: now,
        );
        if (suggestion == null || suggestion.confidence < 60) return d;
        return d.copyWith(
          suggestedCategoryId: suggestion.categoryId,
          suggestedTag: suggestion.suggestedTags.isNotEmpty
              ? suggestion.suggestedTags.first
              : null,
        );
      }).toList(growable: false);
      stepNotifier.value = 2;
      await Future<void>.delayed(const Duration(milliseconds: 160));
      if (dialogShown && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogShown = false;
      }
      if (!mounted) return;
      setState(() {
        _fileName = file.name;
        _drafts = enriched;
      });
      if (parsed.isEmpty) {
        showMihuuToast(
          context,
          isEn
              ? 'No matching statement rows found. Make sure the CSV/PDF contains text.'
              : 'Belum menemukan baris mutasi yang cocok. Pastikan file CSV/PDF berisi teks.',
        );
      } else {
        showMihuuToast(
          context,
          isEn
              ? '${parsed.length} transaction drafts detected!'
              : '${parsed.length} draf transaksi terdeteksi!',
        );
      }
    } on Exception catch (_) {
      if (dialogShown && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (mounted) {
        showMihuuToast(
          context,
          isEn ? 'Failed to read statement file.' : 'Gagal membaca file mutasi.',
        );
      }
    } finally {
      stepNotifier.dispose();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveSelected() async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final selected = _drafts.where((d) => d.selected).toList();
    if (selected.isEmpty) {
      showMihuuToast(
        context,
        isEn
            ? 'Select at least 1 transaction draft first.'
            : 'Pilih minimal 1 draf transaksi dulu ya.',
      );
      return;
    }

    final cards = await ref.read(cardsListProvider.future);
    final expenseCats =
        await ref.read(categoriesByTypeProvider(TransactionKind.expense).future);
    final incomeCats =
        await ref.read(categoriesByTypeProvider(TransactionKind.income).future);

    if (cards.isEmpty || expenseCats.isEmpty || incomeCats.isEmpty) {
      if (mounted) {
        showMihuuToast(
          context,
          isEn ? 'Wallets or categories are not ready yet.' : 'Kartu atau kategori belum siap.',
        );
      }
      return;
    }

    final cardId = _selectedCardId ?? cards.first.id;
    final defaultExpenseCat = expenseCats.last.id;
    final defaultIncomeCat = incomeCats.first.id;

    setState(() => _busy = true);
    try {
      final repo = ref.read(transactionRepositoryProvider);
      var saved = 0;
      for (final d in selected) {
        await repo.saveTransaction(
          title: d.title,
          amount: d.amount,
          type: d.type,
          categoryId: d.suggestedCategoryId ??
              (d.type == TransactionKind.income
                  ? defaultIncomeCat
                  : defaultExpenseCat),
          cardId: cardId,
          occurredAt: d.occurredAt,
          note: d.note,
          tag: d.suggestedTag,
        );
        saved += 1;
      }
      if (!mounted) return;
      showMihuuToast(
        context,
        isEn
            ? '$saved transactions imported!'
            : '$saved transaksi berhasil diimpor!',
      );
      setState(() {
        _drafts = const [];
        _fileName = null;
      });
    } on Exception catch (_) {
      if (mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Failed to save some transactions.'
              : 'Gagal menyimpan sebagian transaksi.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final dateFmt = isEn ? _dateFmtEn : _dateFmtId;
    final cardsAsync = ref.watch(cardsListProvider);
    final selectedCount = _drafts.where((d) => d.selected).length;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Import Statement' : 'Impor Mutasi',
            subtitle: isEn
                ? 'Scan bank & e-wallet CSV / PDF offline'
                : 'Pindai CSV / PDF bank & e-wallet offline',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
              children: [
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.shieldCheck,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isEn
                                ? '100% Processed Offline on Device'
                                : '100% Diproses Offline di HP',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isEn
                            ? 'Your bank or e-wallet statement file is never sent online. It is converted locally into ready-to-save drafts.'
                            : 'File mutasi bank atau e-wallet tidak pernah dikirim ke internet. Sistem langsung mengubahnya menjadi draf siap simpan.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: _fileName == null
                            ? (isEn ? 'Choose CSV / PDF File' : 'Pilih File CSV / PDF')
                            : (isEn ? 'Change File ($_fileName)' : 'Ganti File ($_fileName)'),
                        icon: LucideIcons.upload,
                        expand: true,
                        onPressed: _busy ? null : _pickFile,
                      ),
                    ],
                  ),
                ),
                if (_busy && _drafts.isEmpty) ...[
                  const SizedBox(height: 16),
                  const MihuuImportSkeleton(itemCount: 4),
                ],
                if (_drafts.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  cardsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (cards) {
                      if (cards.isEmpty) return const SizedBox.shrink();
                      final activeId = _selectedCardId ?? cards.first.id;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              isEn ? 'Save to Wallet / Card' : 'Simpan ke Dompet / Kartu',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: cards.map((card) {
                              return MihuuChip(
                                label: card.name,
                                selected: card.id == activeId,
                                onTap: () =>
                                    setState(() => _selectedCardId = card.id),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                        ],
                      );
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEn
                              ? 'Detected Drafts ($selectedCount/${_drafts.length})'
                              : 'Draf Terdeteksi ($selectedCount/${_drafts.length})',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      MihuuButton(
                        label: selectedCount == _drafts.length
                            ? (isEn ? 'Clear' : 'Hapus Pilih')
                            : (isEn ? 'Select All' : 'Pilih Semua'),
                        variant: MihuuButtonVariant.ghost,
                        height: 32,
                        onPressed: () {
                          final selectAll = selectedCount != _drafts.length;
                          setState(() {
                            _drafts = _drafts
                                .map((d) => d.copyWith(selected: selectAll))
                                .toList();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < _drafts.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MihuuPressable(
                        onTap: () {
                          setState(() {
                            final next = List<ImportedTransactionDraft>.from(
                              _drafts,
                            );
                            next[i] =
                                next[i].copyWith(selected: !next[i].selected);
                            _drafts = next;
                          });
                        },
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _drafts[i].selected
                                    ? LucideIcons.circleCheck
                                    : LucideIcons.circle,
                                size: 20,
                                color: _drafts[i].selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _drafts[i].title,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      dateFmt.format(_drafts[i].occurredAt),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                CurrencyFormatter.formatSigned(
                                  _drafts[i].amount,
                                  isIncome:
                                      _drafts[i].type == TransactionKind.income,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color:
                                      _drafts[i].type == TransactionKind.income
                                          ? ds.incomeColor
                                          : ds.expenseColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  MihuuButton(
                    label: isEn
                        ? 'Save $selectedCount Selected Transactions'
                        : 'Simpan $selectedCount Transaksi Terpilih',
                    icon: LucideIcons.check,
                    expand: true,
                    onPressed: _busy ? null : _saveSelected,
                  ),
                ],
                if (_busy) ...[
                  const SizedBox(height: 18),
                  const Center(child: MihuuLoader()),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
