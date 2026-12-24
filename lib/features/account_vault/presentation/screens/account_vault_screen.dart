import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../security/presentation/providers/app_lock_provider.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/favorite_account_entity.dart';
import '../providers/account_vault_providers.dart';

class AccountVaultScreen extends ConsumerStatefulWidget {
  const AccountVaultScreen({super.key});

  @override
  ConsumerState<AccountVaultScreen> createState() => _AccountVaultScreenState();
}

class _AccountVaultScreenState extends ConsumerState<AccountVaultScreen> {
  bool _unlocked = false;
  FavoriteAccountCategory? _filter;
  final TextEditingController _pinCtrl = TextEditingController();
  String? _pinError;

  @override
  void initState() {
    super.initState();
    final lockState = ref.read(appLockProvider);
    _unlocked = !lockState.isEnabled;
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _unlockWithBiometric() async {
    final ok =
        await ref.read(appLockProvider.notifier).authenticateWithBiometrics();
    if (ok && mounted) {
      setState(() {
        _unlocked = true;
        _pinError = null;
      });
    }
  }

  void _verifyPin(bool isEn) {
    final lock = ref.read(appLockProvider);
    if (AppLockNotifier.hashPin(_pinCtrl.text.trim()) == lock.pinHash) {
      setState(() {
        _unlocked = true;
        _pinError = null;
      });
    } else {
      setState(
        () => _pinError = isEn
            ? 'Incorrect PIN, please try again.'
            : 'PIN belum cocok, coba lagi ya.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final lockState = ref.watch(appLockProvider);

    if (!_unlocked) {
      return MihuuThemedScaffold(
        body: Column(
          children: [
            MihuuHeader(
              title: isEn ? 'Account Vault' : 'Brankas Rekening',
              subtitle: isEn
                  ? 'Locked to keep your key numbers safe'
                  : 'Terkunci demi keamanan nomor pentingmu',
              showBack: true,
            ),
            Expanded(
              child: Center(
                child: MihuuSurfaceCard(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        LucideIcons.shieldCheck,
                        size: 38,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isEn
                            ? 'Enter PIN to unlock vault'
                            : 'Masukkan PIN untuk membuka brankas',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuTextField(
                        controller: _pinCtrl,
                        label: 'PIN',
                        hint: '••••',
                        obscureText: true,
                        keyboardType: TextInputType.number,
                      ),
                      if (_pinError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _pinError!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: ds.expenseColor,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: isEn ? 'Unlock Vault' : 'Buka Brankas',
                        icon: LucideIcons.unlock,
                        expand: true,
                        onPressed: () => _verifyPin(isEn),
                      ),
                      if (lockState.biometricEnabled) ...[
                        const SizedBox(height: 10),
                        MihuuButton(
                          label: isEn
                              ? 'Use Fingerprint'
                              : 'Gunakan Sidik Jari',
                          icon: LucideIcons.fingerprintPattern,
                          variant: MihuuButtonVariant.soft,
                          expand: true,
                          onPressed: _unlockWithBiometric,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final accountsAsync = ref.watch(favoriteAccountsProvider);

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: 4,
          bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Number' : 'Tambah Nomor',
          onPressed: () => _showAddAccountSheet(context, ref, isEn),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Account & VA Vault' : 'Brankas Rekening & VA',
            subtitle: isEn
                ? '1-tap copy — 100% stored offline'
                : 'Salin 1 ketuk — 100% tersimpan offline',
            showBack: true,
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                MihuuChip(
                  label: isEn ? 'All' : 'Semua',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                const SizedBox(width: 6),
                for (final cat in FavoriteAccountCategory.values) ...[
                  MihuuChip(
                    label: cat.label,
                    selected: _filter == cat,
                    onTap: () => setState(() => _filter = cat),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: accountsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load vault data.'
                      : 'Data brankas belum bisa dimuat.',
                ),
              ),
              data: (accounts) {
                final filtered = _filter == null
                    ? accounts
                    : accounts.where((a) => a.category == _filter).toList();
                if (filtered.isEmpty) {
                  return Center(
                    child: MihuuSurfaceCard(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.vault,
                            size: 36,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isEn
                                ? 'No saved numbers yet'
                                : 'Belum ada nomor tersimpan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Save your bank accounts, electricity meter, or favorite WiFi VA here.'
                                : 'Simpan rekening bank, meteran PLN, atau VA WiFi favorit di sini.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final acc = filtered[index];
                    return MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconFor(acc.category),
                              size: 19,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  acc.label,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${acc.providerName}${acc.accountHolder != null ? ' • ${acc.accountHolder}' : ''}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  acc.accountNumber,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MihuuIconButton(
                            icon: LucideIcons.copy,
                            tooltip: isEn ? 'Copy number' : 'Salin nomor',
                            size: 38,
                            iconSize: 17,
                            color: theme.colorScheme.primary,
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: acc.accountNumber),
                              );
                              await HapticFeedback.lightImpact();
                              if (context.mounted) {
                                showMihuuToast(
                                  context,
                                  isEn
                                      ? '"${acc.label}" copied!'
                                      : 'Nomor "${acc.label}" disalin!',
                                );
                              }
                            },
                          ),
                          const SizedBox(width: 6),
                          MihuuIconButton(
                            icon: LucideIcons.trash2,
                            tooltip: isEn ? 'Delete' : 'Hapus',
                            size: 38,
                            iconSize: 16,
                            color: ds.expenseColor,
                            onPressed: () async {
                              final ok = await showMihuuConfirmDialog(
                                context,
                                title: isEn
                                    ? 'Delete "${acc.label}"?'
                                    : 'Hapus "${acc.label}"?',
                                message: isEn
                                    ? 'This number will be removed from the vault.'
                                    : 'Nomor ini akan dihapus dari brankas.',
                              );
                              if (ok) {
                                await ref
                                    .read(accountVaultRepositoryProvider)
                                    .deleteAccount(acc.id);
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(FavoriteAccountCategory category) {
    return switch (category) {
      FavoriteAccountCategory.bank => LucideIcons.landmark,
      FavoriteAccountCategory.ewallet => LucideIcons.wallet,
      FavoriteAccountCategory.pln => LucideIcons.zap,
      FavoriteAccountCategory.wifi => LucideIcons.wifi,
      FavoriteAccountCategory.other => LucideIcons.hash,
    };
  }

  Future<void> _showAddAccountSheet(
    BuildContext context,
    WidgetRef ref,
    bool isEn,
  ) {
    final labelCtrl = TextEditingController();
    final providerCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final holderCtrl = TextEditingController();
    var category = FavoriteAccountCategory.bank;

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final ds = MihuuDesignSystem.of(sheetCtx);
            final bottom = MediaQuery.viewInsetsOf(sheetCtx).bottom;
            return Container(
              decoration: BoxDecoration(
                color: ds.cardBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isEn ? 'Save New Number' : 'Simpan Nomor Baru',
                      style: Theme.of(sheetCtx)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: FavoriteAccountCategory.values.map((cat) {
                        return MihuuChip(
                          label: cat.label,
                          selected: category == cat,
                          onTap: () => setSheetState(() => category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    MihuuTextField(
                      controller: labelCtrl,
                      label: 'Label',
                      hint: isEn
                          ? 'e.g. Personal BCA / Home Meter'
                          : 'Mis. BCA Pribadi / Meteran Rumah',
                    ),
                    const SizedBox(height: 10),
                    MihuuTextField(
                      controller: providerCtrl,
                      label: isEn ? 'Bank / Provider' : 'Bank / Penyedia',
                      hint: isEn
                          ? 'e.g. BCA, Mandiri, PLN, Biznet'
                          : 'Mis. BCA, Mandiri, PLN, Biznet',
                    ),
                    const SizedBox(height: 10),
                    MihuuTextField(
                      controller: numberCtrl,
                      label: isEn
                          ? 'Account / VA / Customer ID'
                          : 'Nomor Rekening / VA / ID Pelanggan',
                      hint: '1234567890',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    MihuuTextField(
                      controller: holderCtrl,
                      label: isEn
                          ? 'Account Holder (optional)'
                          : 'Atas Nama (opsional)',
                      hint: isEn ? 'Owner name' : 'Nama pemilik',
                    ),
                    const SizedBox(height: 16),
                    MihuuButton(
                      label: isEn ? 'Save to Vault' : 'Simpan ke Brankas',
                      icon: LucideIcons.check,
                      expand: true,
                      onPressed: () async {
                        final label = labelCtrl.text.trim();
                        final provider = providerCtrl.text.trim();
                        final number = numberCtrl.text.trim();
                        if (label.isEmpty ||
                            provider.isEmpty ||
                            number.isEmpty) {
                          showMihuuToast(
                            sheetCtx,
                            isEn
                                ? 'Please fill in label, provider, and number.'
                                : 'Lengkapi label, penyedia, dan nomornya ya.',
                          );
                          return;
                        }
                        await ref
                            .read(accountVaultRepositoryProvider)
                            .addAccount(
                              label: label,
                              category: category,
                              providerName: provider,
                              accountNumber: number,
                              accountHolder: holderCtrl.text,
                            );
                        if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
