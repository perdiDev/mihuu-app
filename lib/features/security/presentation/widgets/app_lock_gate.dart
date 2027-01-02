import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../providers/app_lock_provider.dart';

class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  String _pin = '';
  String? _error;
  bool _triedBiometric = false;
  bool _authenticatingBiometrics = false;
  bool _skipNextResumeLock = false;
  bool _showPrivacyShield = false;
  DateTime? _pausedAt;

  Future<void> _authenticateBiometrics() async {
    if (_authenticatingBiometrics) return;
    _authenticatingBiometrics = true;
    try {
      final ok =
          await ref.read(appLockProvider.notifier).authenticateWithBiometrics();
      if (ok) {
        _pausedAt = null;
        _skipNextResumeLock = true;
      }
    } finally {
      _authenticatingBiometrics = false;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lockState = ref.read(appLockProvider);
    final shieldEnabled = lockState.privacyShieldEnabled;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      if (shieldEnabled && !_showPrivacyShield && mounted) {
        setState(() => _showPrivacyShield = true);
      }
      if (state == AppLifecycleState.paused) {
        if (!_authenticatingBiometrics) {
          _pausedAt ??= DateTime.now().toUtc();
          if (lockState.gracePeriod == AutoLockGracePeriod.immediate) {
            ref.read(appLockProvider.notifier).lock();
            _triedBiometric = false;
          }
        }
      }
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (_skipNextResumeLock || _authenticatingBiometrics) {
        _skipNextResumeLock = false;
      } else if (pausedAt != null &&
          lockState.isEnabled &&
          lockState.gracePeriod.hasElapsed(pausedAt, DateTime.now().toUtc())) {
        ref.read(appLockProvider.notifier).lock();
        _triedBiometric = false;
      }
      if (_showPrivacyShield && mounted) {
        setState(() => _showPrivacyShield = false);
      }
    }
  }

  void _onDigit(String d) {
    final expectedLength = ref.read(appLockProvider).pinLength;
    final maxLength = expectedLength ?? 6;
    if (_pin.length >= maxLength) return;
    setState(() {
      _error = null;
      _pin += d;
    });
    final shouldVerify = expectedLength != null
        ? _pin.length == expectedLength
        : (_pin.length == 4 || _pin.length == 6);
    if (shouldVerify) {
      final ok = ref.read(appLockProvider.notifier).verifyAndUnlock(_pin);
      if (ok) {
        HapticFeedback.lightImpact();
        setState(() {
          _pin = '';
          _error = null;
        });
      } else if (expectedLength != null || _pin.length == 6) {
        final s = AppStrings.of(ref.read(userProfileProvider).language);
        HapticFeedback.heavyImpact();
        ref.read(appLockProvider.notifier).recordFailedPinAttempt();
        setState(() {
          _pin = '';
          _error = s.appLockWrongPin;
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _error = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockState = ref.watch(appLockProvider);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);

    if (lockState.isLocked) {
      if (lockState.biometricEnabled && !_triedBiometric) {
        _triedBiometric = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _authenticateBiometrics();
        });
      }
      return _PinLockScreen(
        pinLength: _pin.length,
        expectedPinLength: lockState.pinLength,
        error: _error,
        biometricEnabled: lockState.biometricEnabled,
        strings: s,
        onDigit: _onDigit,
        onBackspace: _onBackspace,
        onBiometric: _authenticateBiometrics,
      );
    }

    if (_showPrivacyShield && lockState.privacyShieldEnabled) {
      return Stack(
        children: [
          widget.child,
          Positioned.fill(child: _AppSwitcherPrivacyShield(strings: s)),
        ],
      );
    }

    return widget.child;
  }
}

class _AppSwitcherPrivacyShield extends StatelessWidget {
  const _AppSwitcherPrivacyShield({required this.strings});
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: ColoredBox(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.88),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Icon(
                    LucideIcons.cat,
                    size: 38,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Mihuu',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.appLockShieldSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinLockScreen extends StatelessWidget {
  const _PinLockScreen({
    required this.pinLength,
    required this.expectedPinLength,
    required this.error,
    required this.biometricEnabled,
    required this.strings,
    required this.onDigit,
    required this.onBackspace,
    required this.onBiometric,
  });

  final int pinLength;
  final int? expectedPinLength;
  final String? error;
  final bool biometricEnabled;
  final AppStrings strings;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onBiometric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final dotCount = expectedPinLength ?? (pinLength > 4 ? 6 : 4);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    LucideIcons.lock,
                    size: 28,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  strings.appLockTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.appLockSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(dotCount, (i) {
                    final filled = i < pinLength;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.14),
                      ),
                    );
                  }),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: 260,
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final d in [
                        '1',
                        '2',
                        '3',
                        '4',
                        '5',
                        '6',
                        '7',
                        '8',
                        '9',
                      ])
                        _PinKey(label: d, onTap: () => onDigit(d)),
                      if (biometricEnabled)
                        _PinIconKey(
                          icon: LucideIcons.fingerprint,
                          color: theme.colorScheme.primary,
                          onTap: onBiometric,
                        )
                      else
                        const SizedBox(width: 72, height: 64),
                      _PinKey(label: '0', onTap: () => onDigit('0')),
                      _PinIconKey(
                        icon: LucideIcons.delete,
                        color: ds.expenseColor,
                        onTap: onBackspace,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.92,
      child: Container(
        width: 72,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ds.cardBorder.withValues(alpha: 0.6)),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}

class _PinIconKey extends StatelessWidget {
  const _PinIconKey({
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.92,
      child: SizedBox(
        width: 72,
        height: 64,
        child: Center(child: Icon(icon, size: 24, color: color)),
      ),
    );
  }
}
