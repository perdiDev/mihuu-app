import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_skeleton.dart';
import '../../../../core/widgets/mihuu_step_progress_dialog.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/bank_statement_parser.dart';

class StatementImportScreen extends ConsumerStatefulWidget {
  const StatementImportScreen({super.key});

  @override
  ConsumerState<StatementImportScreen> createState() =>
      _StatementImportScreenState();
}

class _StatementImportScreenState extends ConsumerState<StatementImportScreen> {
  static final _dateFmt = DateFormat('d MMM yyyy', 'id_ID');

  String? _fileName;
  List<ImportedTransactionDraft> _drafts = const [];
  bool _busy = false;
  int? _selectedCardId;

  Future<void> _pickFile() async {
    final stepNotifier = ValueNotifier<int>(0);
    var dialogShown = false;
    setState(() => _busy = true);
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: 'Pilih Mutasi CSV / PDF',
        type: FileType.custom,
        allowedExtensions: ['csv', 'pdf'],
      );
      if (files.isEmpty) return;
      if (mounted) {
        showMihuuStepProgressDialog(
          context,
          title: 'Memproses mutasi...',
          steps: const [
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
      stepNotifier.value = 2;
      await Future<void>.delayed(const Duration(milliseconds: 160));
      if (dialogShown && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogShown = false;
      }
      if (!mounted) return;
      setState(() {
        _fileName = file.name;
        _drafts = parsed;
      });
      if (parsed.isEmpty) {
        showMihuuToast(
          context,
          'Belum menemukan baris mutasi yang cocok. Pastikan file CSV/PDF berisi teks.',
        );
      } else {
        showMihuuToast(context, '${parsed.length} draf transaksi terdeteksi!');
      }
    } on Exception catch (_) {
      if (dialogShown && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (mounted) {
        showMihuuToast(context, 'Gagal membaca file mutasi.');
      }
    } finally {
      stepNotifier.dispose();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveSelected() async {
    final selected = _drafts.where((d) => d.selected).toList();
    if (selected.isEmpty) {
      showMihuuToast(context, 'Pilih minimal 1 draf transaksi dulu ya.');
      return;
    }

    final cards = await ref.read(cardsListProvider.future);
    final expenseCats =
        await ref.read(categoriesByTypeProvider(TransactionKind.expense).future);
    final incomeCats =
        await ref.read(categoriesByTypeProvider(TransactionKind.income).future);

    if (cards.isEmpty || expenseCats.isEmpty || incomeCats.isEmpty) {
      if (mounted) {
        showMihuuToast(context, 'Kartu atau kategori belum siap.');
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
          categoryId: d.type == TransactionKind.income
              ? defaultIncomeCat
              : defaultExpenseCat,
          cardId: cardId,
          occurredAt: d.occurredAt,
          note: d.note,
        );
        saved += 1;
      }
      if (!mounted) return;
      showMihuuToast(context, '$saved transaksi berhasil diimpor!');
      setState(() {
        _drafts = const [];
        _fileName = null;
      });
    } on Exception catch (_) {
      if (mounted) {
        showMihuuToast(context, 'Gagal menyimpan sebagian transaksi.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final cardsAsync = ref.watch(cardsListProvider);
    final selectedCount = _drafts.where((d) => d.selected).length;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Impor Mutasi',
            subtitle: 'Pindai CSV / PDF bank & e-wallet offline',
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
                            '100% Diproses Offline di HP',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'File mutasi bank atau e-wallet tidak pernah dikirim ke internet. Sistem langsung mengubahnya menjadi draf siap simpan.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: _fileName == null
                            ? 'Pilih File CSV / PDF'
                            : 'Ganti File ($_fileName)',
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
                              'Simpan ke Dompet / Kartu:',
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
                          'Draf Terdeteksi ($selectedCount/${_drafts.length})',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      MihuuButton(
                        label: selectedCount == _drafts.length
                            ? 'Hapus Pilih'
                            : 'Pilih Semua',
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
                                      _dateFmt.format(_drafts[i].occurredAt),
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
                    label: 'Simpan $selectedCount Transaksi Terpilih',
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
