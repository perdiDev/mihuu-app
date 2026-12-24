import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../providers/card_providers.dart';
import 'card_icon_helper.dart';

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

  late CardType _kind;
  late String _iconKey;
  late int _colorHex;
  bool _isHidden = false;
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _nameController.text = existing.name;
      _balanceController.text = existing.initialBalance.toString();
      _kind = existing.kind;
      _iconKey = existing.iconKey;
      _colorHex = existing.colorHex;
      _isHidden = existing.isHidden;
    } else {
      _kind = CardType.bank;
      _iconKey = _kind.defaultIconKey;
      _colorHex = cardColorChoices.first;
      _balanceController.text = '0';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final rawBalance = _balanceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final initialBalance =
        rawBalance.isEmpty ? 0 : RupiahInputFormatter.parse(rawBalance);
    if (initialBalance == null || initialBalance < 0) {
      setState(
        () => _errorMessage = isEn
            ? 'Starting balance is not valid.'
            : 'Saldo awal tidak valid ya.',
      );
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    try {
      await ref.read(saveCardUseCaseProvider).call(
            id: widget.existing?.id,
            name: _nameController.text,
            kind: _kind,
            initialBalance: initialBalance,
            colorHex: _colorHex,
            iconKey: _iconKey,
            isHidden: _isHidden,
          );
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
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final isEditing = widget.existing != null;
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);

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
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 6),
                    child: Text(
                      isEn ? 'Starting balance (Rp)' : 'Saldo awal (Rp)',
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
                    child: TextField(
                      controller: _balanceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [RupiahInputFormatter()],
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        prefixText: 'Rp ',
                        prefixStyle: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                        hintText: '0',
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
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
