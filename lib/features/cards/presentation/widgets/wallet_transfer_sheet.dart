import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/card_entity.dart';
import '../providers/card_providers.dart';
import 'card_icon_helper.dart';

/// Opens a clean bottom sheet for transferring funds between two wallets
/// with a 1-tap animated rotating swap button between "Dari" and "Ke".
Future<void> showWalletTransferSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _WalletTransferSheet(),
  );
}

class _WalletTransferSheet extends ConsumerStatefulWidget {
  const _WalletTransferSheet();

  @override
  ConsumerState<_WalletTransferSheet> createState() =>
      _WalletTransferSheetState();
}

class _WalletTransferSheetState extends ConsumerState<_WalletTransferSheet> {
  static const _quickAmounts = [50000, 100000, 250000, 500000];

  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  int? _fromCardId;
  int? _toCardId;
  double _swapTurns = 0;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int _parseAmount() {
    final digits = _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  void _swapWallets() {
    if (_fromCardId == null || _toCardId == null) return;
    HapticFeedback.lightImpact();
    setState(() {
      final temp = _fromCardId;
      _fromCardId = _toCardId;
      _toCardId = temp;
      _swapTurns += 0.5;
      _error = null;
    });
  }

  Future<void> _submit(List<CardEntity> cards) async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final fromCard = cards.where((c) => c.id == _fromCardId).firstOrNull;
    final toCard = cards.where((c) => c.id == _toCardId).firstOrNull;
    final amount = _parseAmount();

    if (fromCard == null || toCard == null) {
      setState(
        () => _error = isEn
            ? 'Choose both source and destination wallets first.'
            : 'Pilih dompet asal dan tujuan dulu ya.',
      );
      return;
    }
    if (fromCard.id == toCard.id) {
      setState(
        () => _error = isEn
            ? 'Source and destination wallets cannot be the same.'
            : 'Dompet asal dan tujuan tidak boleh sama.',
      );
      return;
    }
    if (amount <= 0) {
      setState(
        () => _error = isEn
            ? 'Enter a transfer amount greater than Rp0.'
            : 'Masukkan nominal transfer lebih dari Rp0.',
      );
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final expenseCats = await ref.read(
        categoriesByTypeProvider(TransactionKind.expense).future,
      );
      final incomeCats = await ref.read(
        categoriesByTypeProvider(TransactionKind.income).future,
      );
      if (expenseCats.isEmpty || incomeCats.isEmpty) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _error = isEn
              ? 'Transaction categories are not ready yet.'
              : 'Kategori transaksi belum siap.';
        });
        return;
      }

      final expenseCat = expenseCats.last;
      final incomeCat = incomeCats.first;
      final now = DateTime.now();
      final customNote = _noteCtrl.text.trim();
      final transferTag = '#transfer';
      final repo = ref.read(transactionRepositoryProvider);

      await repo.saveTransaction(
        title: 'Transfer ke ${toCard.name}',
        amount: amount,
        type: TransactionKind.expense,
        categoryId: expenseCat.id,
        cardId: fromCard.id,
        occurredAt: now,
        note: customNote.isEmpty
            ? 'Pindah saldo dari ${fromCard.name} ke ${toCard.name}'
            : customNote,
        tag: transferTag,
      );

      await repo.saveTransaction(
        title: 'Transfer dari ${fromCard.name}',
        amount: amount,
        type: TransactionKind.income,
        categoryId: incomeCat.id,
        cardId: toCard.id,
        occurredAt: now,
        note: customNote.isEmpty
            ? 'Saldo masuk dari ${fromCard.name}'
            : customNote,
        tag: transferTag,
      );

      HapticFeedback.mediumImpact();
      if (!mounted) return;
      Navigator.of(context).pop();
      showMihuuToast(
        context,
        isEn
            ? 'Transfer of ${CurrencyFormatter.format(amount)} recorded!'
            : 'Transfer ${CurrencyFormatter.format(amount)} berhasil dicatat!',
      );
    } on Exception catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = isEn
            ? 'Transfer could not be saved yet. Try again.'
            : 'Transfer belum berhasil disimpan. Coba lagi ya.';
      });
    }
  }

  Future<CardEntity?> _pickWallet({
    required List<CardEntity> cards,
    required String title,
    required int? selectedId,
  }) {
    return showModalBottomSheet<CardEntity>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final ds = MihuuDesignSystem.of(sheetCtx);
        return Container(
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            20 + MediaQuery.viewPaddingOf(sheetCtx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(sheetCtx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final card in cards)
                    MihuuChip(
                      label: card.name,
                      icon: cardIconFromKey(card.iconKey),
                      selected: card.id == selectedId,
                      onTap: () => Navigator.of(sheetCtx).pop(card),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final cardsAsync = ref.watch(cardsListProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
        child: cardsAsync.when(
          loading: () => const SizedBox(
            height: 180,
            child: Center(child: MihuuLoader(size: 24)),
          ),
          error: (_, _) => SizedBox(
            height: 120,
            child: Center(
              child: Text(
                isEn
                    ? 'Could not load wallet list yet.'
                    : 'Daftar dompet belum bisa dimuat.',
              ),
            ),
          ),
          data: (cards) {
            if (cards.length < 2) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Icon(
                    LucideIcons.arrowLeftRight,
                    size: 28,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isEn
                        ? 'Needs at least 2 wallets'
                        : 'Butuh minimal 2 dompet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isEn
                        ? 'Add one more card or wallet so you can move balances easily.'
                        : 'Tambahkan satu kartu atau dompet lagi supaya bisa pindah saldo dengan mudah.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  MihuuButton(
                    label: isEn ? 'Got it' : 'Mengerti',
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              );
            }

            if (_fromCardId == null || _toCardId == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                setState(() {
                  _fromCardId ??= cards.first.id;
                  _toCardId ??= cards[1].id;
                });
              });
            }

            final fromCard =
                cards.where((c) => c.id == _fromCardId).firstOrNull ??
                    cards.first;
            final toCard =
                cards.where((c) => c.id == _toCardId).firstOrNull ?? cards[1];

            return Column(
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
                        isEn ? 'Wallet Transfer' : 'Transfer Antar Dompet',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    MihuuIconButton(
                      icon: LucideIcons.x,
                      tooltip: isEn ? 'Close' : 'Tutup',
                      size: 36,
                      iconSize: 18,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      children: [
                        _WalletSelectorCard(
                          label: isEn ? 'From' : 'Dari',
                          card: fromCard,
                          onTap: () async {
                            final picked = await _pickWallet(
                              cards: cards,
                              title: isEn
                                  ? 'Choose Source Wallet'
                                  : 'Pilih Dompet Asal',
                              selectedId: _fromCardId,
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _fromCardId = picked.id;
                                _error = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        _WalletSelectorCard(
                          label: isEn ? 'To' : 'Ke',
                          card: toCard,
                          onTap: () async {
                            final picked = await _pickWallet(
                              cards: cards,
                              title: isEn
                                  ? 'Choose Destination Wallet'
                                  : 'Pilih Dompet Tujuan',
                              selectedId: _toCardId,
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _toCardId = picked.id;
                                _error = null;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    MihuuPressable(
                      onTap: _swapWallets,
                      pressedScale: 0.9,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ds.cardBackground,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: AnimatedRotation(
                          turns: _swapTurns,
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            LucideIcons.arrowUpDown,
                            size: 18,
                            color: ds.onPrimarySafe,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _error != null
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
                          controller: _amountCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [RupiahInputFormatter()],
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: const InputDecoration(
                            hintText: '100.000',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in _quickAmounts)
                      MihuuChip(
                        label: CurrencyFormatter.format(preset),
                        selected: _parseAmount() == preset,
                        onTap: () => setState(() {
                          _amountCtrl.text = preset.toString();
                          _error = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                MihuuTextField(
                  controller: _noteCtrl,
                  label: isEn ? 'Note (optional)' : 'Catatan (opsional)',
                  hint: isEn ? 'e.g. Top up e-wallet' : 'Mis. Top up e-wallet',
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ds.expenseColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                MihuuButton(
                  label: _saving
                      ? (isEn ? 'Saving...' : 'Menyimpan...')
                      : (isEn ? 'Record Transfer' : 'Catat Transfer'),
                  icon: LucideIcons.arrowLeftRight,
                  expand: true,
                  onPressed: _saving ? null : () => _submit(cards),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WalletSelectorCard extends StatelessWidget {
  const _WalletSelectorCard({
    required this.label,
    required this.card,
    required this.onTap,
  });

  final String label;
  final CardEntity card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Color(card.colorHex).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                cardIconFromKey(card.iconKey),
                size: 18,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    card.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
