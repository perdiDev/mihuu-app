import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../providers/app_lock_provider.dart';

class PrivacyLockScreen extends ConsumerStatefulWidget {
  const PrivacyLockScreen({super.key});

  @override
  ConsumerState<PrivacyLockScreen> createState() => _PrivacyLockScreenState();
}

class _PrivacyLockScreenState extends ConsumerState<PrivacyLockScreen> {
  final _pinCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<bool> _verifyCurrentCredentials() async {
    final lockState = ref.read(appLockProvider);
    if (!lockState.isEnabled) return true;
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final verified = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VerifyCurrentPinSheet(isEn: isEn),
    );
    return verified == true;
  }

  Future<void> _savePin() async {
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final pin = _pinCtrl.text.trim();
    if (!RegExp(r'^\d{4}(\d{2})?$').hasMatch(pin)) {
      setState(() => _error = s.privacyPinInvalidError);
      return;
    }
    setState(() => _error = null);
    if (ref.read(appLockProvider).isEnabled) {
      final ok = await _verifyCurrentCredentials();
      if (!ok || !mounted) return;
    }
    await ref.read(appLockProvider.notifier).setPin(pin);
    _pinCtrl.clear();
    if (mounted) {
      showMihuuToast(context, s.privacyPinSavedToast);
    }
  }

  Future<void> _disableLock() async {
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final ok = await _verifyCurrentCredentials();
    if (!ok || !mounted) return;
    await ref.read(appLockProvider.notifier).disableLock();
    if (mounted) {
      showMihuuToast(context, s.privacyLockDisabledToast);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockState = ref.watch(appLockProvider);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final timeFormat =
        DateFormat('d MMM yyyy • HH:mm', profile.language.localeCode);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: s.privacyLockScreenTitle,
            subtitle: s.privacyLockScreenSubtitle,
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
                            lockState.isEnabled
                                ? LucideIcons.shieldCheck
                                : LucideIcons.lock,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            lockState.isEnabled
                                ? s.privacyPinActiveTitle
                                : s.privacyPinSetupTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      MihuuTextField(
                        controller: _pinCtrl,
                        label: lockState.isEnabled
                            ? s.privacyPinChangeLabel
                            : s.privacyPinLabel,
                        hint: s.privacyPinHint,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        textCapitalization: TextCapitalization.none,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: lockState.isEnabled
                            ? s.privacyPinSaveNewButton
                            : s.privacyPinEnableButton,
                        icon: LucideIcons.check,
                        expand: true,
                        onPressed: _savePin,
                      ),
                      if (lockState.isEnabled) ...[
                        const SizedBox(height: 8),
                        MihuuButton(
                          label: s.privacyLockDisableButton,
                          variant: MihuuButtonVariant.secondary,
                          expand: true,
                          onPressed: _disableLock,
                        ),
                      ],
                    ],
                  ),
                ),
                if (lockState.isEnabled) ...[
                  const SizedBox(height: 14),
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.fingerprint,
                          size: 22,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.privacyBiometricTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.privacyBiometricDesc,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        MihuuChip(
                          label: lockState.biometricEnabled
                              ? s.privacyStatusOn
                              : s.privacyStatusOff,
                          selected: lockState.biometricEnabled,
                          onTap: () => ref
                              .read(appLockProvider.notifier)
                              .setBiometricEnabled(!lockState.biometricEnabled),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.timer,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.privacyGracePeriodTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.privacyGracePeriodDesc,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final period in AutoLockGracePeriod.values)
                              MihuuChip(
                                label: s.privacyGracePeriodLabel(period.name),
                                selected: lockState.gracePeriod == period,
                                onTap: () => ref
                                    .read(appLockProvider.notifier)
                                    .setGracePeriod(period),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.eyeOff,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.privacyShieldTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.privacyShieldDesc,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MihuuChip(
                        label: lockState.privacyShieldEnabled
                            ? s.privacyStatusOn
                            : s.privacyStatusOff,
                        selected: lockState.privacyShieldEnabled,
                        onTap: () => ref
                            .read(appLockProvider.notifier)
                            .setPrivacyShieldEnabled(
                              !lockState.privacyShieldEnabled,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        s.privacyAuditLogTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (lockState.auditLog.isNotEmpty)
                      MihuuPressable(
                        onTap: () async {
                          await ref
                              .read(appLockProvider.notifier)
                              .clearAuditLog();
                          if (context.mounted) {
                            showMihuuToast(
                              context,
                              s.privacyAuditLogClearedToast,
                            );
                          }
                        },
                        child: Text(
                          s.privacyAuditLogClear,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: ds.expenseColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (lockState.auditLog.isEmpty)
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      s.privacyAuditLogEmpty,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < lockState.auditLog.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.06),
                            ),
                          _AuditLogRow(
                            entry: lockState.auditLog[i],
                            formattedTime: timeFormat.format(
                              lockState.auditLog[i].timestampUtc.toLocal(),
                            ),
                            strings: s,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditLogRow extends StatelessWidget {
  const _AuditLogRow({
    required this.entry,
    required this.formattedTime,
    required this.strings,
  });

  final PrivacyAuditEntry entry;
  final String formattedTime;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isFailed = entry.event == PrivacyAuditEvent.failedPin;
    final isUnlock = entry.event == PrivacyAuditEvent.unlockedPin ||
        entry.event == PrivacyAuditEvent.unlockedBiometric;
    final accent = isFailed
        ? ds.expenseColor
        : (isUnlock ? ds.incomeColor : theme.colorScheme.onSurfaceVariant);
    final icon = isFailed
        ? LucideIcons.shieldAlert
        : (isUnlock ? LucideIcons.shieldCheck : LucideIcons.lock);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.privacyAuditEventLabel(entry.event.key),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isFailed ? ds.expenseColor : null,
                  ),
                ),
                Text(
                  formattedTime,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifyCurrentPinSheet extends ConsumerStatefulWidget {
  const _VerifyCurrentPinSheet({required this.isEn});

  final bool isEn;

  @override
  ConsumerState<_VerifyCurrentPinSheet> createState() =>
      _VerifyCurrentPinSheetState();
}

class _VerifyCurrentPinSheetState
    extends ConsumerState<_VerifyCurrentPinSheet> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _verify() {
    final pin = _ctrl.text.trim();
    final ok = ref.read(appLockProvider.notifier).verifyCurrentPin(pin);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ref.read(appLockProvider.notifier).recordFailedPinAttempt();
      setState(
        () => _error = widget.isEn
            ? 'Current PIN does not match.'
            : 'PIN saat ini belum cocok.',
      );
    }
  }

  Future<void> _verifyWithBiometric() async {
    final ok =
        await ref.read(appLockProvider.notifier).authenticateWithBiometrics();
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    final biometricEnabled =
        ref.watch(appLockProvider.select((s) => s.biometricEnabled));
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEn ? 'Verify Current PIN' : 'Verifikasi PIN Saat Ini',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isEn
                ? 'Enter your active PIN to continue.'
                : 'Masukkan PIN aktifmu untuk melanjutkan.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          MihuuTextField(
            controller: _ctrl,
            label: isEn ? 'Current PIN' : 'PIN Saat Ini',
            hint: '••••',
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            textCapitalization: TextCapitalization.none,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 14),
          MihuuButton(
            label: isEn ? 'Confirm' : 'Konfirmasi',
            icon: LucideIcons.shieldCheck,
            expand: true,
            onPressed: _verify,
          ),
          if (biometricEnabled) ...[
            const SizedBox(height: 8),
            MihuuButton(
              label: isEn ? 'Use Biometrics' : 'Pakai Biometrik',
              icon: LucideIcons.fingerprint,
              variant: MihuuButtonVariant.secondary,
              expand: true,
              onPressed: _verifyWithBiometric,
            ),
          ],
        ],
      ),
    );
  }
}
