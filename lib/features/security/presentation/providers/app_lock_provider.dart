import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

enum PrivacyAuditEvent {
  unlockedPin('unlocked_pin', 'Terbuka dengan PIN'),
  unlockedBiometric('unlocked_biometric', 'Terbuka dengan Biometrik'),
  failedPin('failed_pin', 'Percobaan PIN gagal'),
  appLocked('app_locked', 'Aplikasi dikunci');

  const PrivacyAuditEvent(this.key, this.label);
  final String key;
  final String label;

  static PrivacyAuditEvent fromKey(String key) {
    for (final e in values) {
      if (e.key == key) return e;
    }
    return appLocked;
  }
}

class PrivacyAuditEntry {
  const PrivacyAuditEntry({
    required this.timestampUtc,
    required this.event,
  });

  final DateTime timestampUtc;
  final PrivacyAuditEvent event;

  Map<String, dynamic> toJson() => {
        't': timestampUtc.toIso8601String(),
        'e': event.key,
      };

  factory PrivacyAuditEntry.fromJson(Map<String, dynamic> json) {
    return PrivacyAuditEntry(
      timestampUtc:
          DateTime.tryParse(json['t'] as String? ?? '')?.toUtc() ??
              DateTime.now().toUtc(),
      event: PrivacyAuditEvent.fromKey(json['e'] as String? ?? ''),
    );
  }
}

enum AutoLockGracePeriod {
  immediate(0, 'Langsung'),
  sec30(30, '30 detik'),
  min1(60, '1 menit'),
  min5(300, '5 menit');

  const AutoLockGracePeriod(this.seconds, this.label);
  final int seconds;
  final String label;

  static AutoLockGracePeriod fromSeconds(int seconds) {
    for (final p in values) {
      if (p.seconds == seconds) return p;
    }
    return immediate;
  }

  bool hasElapsed(DateTime pausedAt, DateTime resumedAt) {
    if (seconds == 0) return true;
    return resumedAt.difference(pausedAt).inSeconds >= seconds;
  }
}

class AppLockState {
  const AppLockState({
    this.pinHash,
    this.biometricEnabled = false,
    this.isLocked = false,
    this.privacyShieldEnabled = true,
    this.gracePeriod = AutoLockGracePeriod.immediate,
    this.auditLog = const [],
  });

  final String? pinHash;
  final bool biometricEnabled;
  final bool isLocked;
  final bool privacyShieldEnabled;
  final AutoLockGracePeriod gracePeriod;
  final List<PrivacyAuditEntry> auditLog;

  bool get isEnabled => pinHash != null && pinHash!.isNotEmpty;

  AppLockState copyWith({
    String? pinHash,
    bool clearPin = false,
    bool? biometricEnabled,
    bool? isLocked,
    bool? privacyShieldEnabled,
    AutoLockGracePeriod? gracePeriod,
    List<PrivacyAuditEntry>? auditLog,
  }) {
    return AppLockState(
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      isLocked: isLocked ?? this.isLocked,
      privacyShieldEnabled: privacyShieldEnabled ?? this.privacyShieldEnabled,
      gracePeriod: gracePeriod ?? this.gracePeriod,
      auditLog: auditLog ?? this.auditLog,
    );
  }
}

class AppLockNotifier extends Notifier<AppLockState> {
  static const _kPinHash = 'mihuu_lock_pin_hash';
  static const _kBiometric = 'mihuu_lock_biometric';
  static const _kPrivacyShield = 'mihuu_privacy_shield_enabled';
  static const _kGracePeriodSeconds = 'mihuu_lock_grace_period_seconds';
  static const _kAuditLog = 'mihuu_privacy_audit_log';
  static const _maxAuditEntries = 50;

  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  AppLockState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final hash = prefs.getString(_kPinHash);
    final bio = prefs.getBool(_kBiometric) ?? false;
    final shield = prefs.getBool(_kPrivacyShield) ?? true;
    final graceSeconds = prefs.getInt(_kGracePeriodSeconds) ?? 0;
    final enabled = hash != null && hash.isNotEmpty;
    final rawLog = prefs.getString(_kAuditLog);
    final parsedLog = _decodeLog(rawLog);
    return AppLockState(
      pinHash: hash,
      biometricEnabled: bio,
      isLocked: enabled,
      privacyShieldEnabled: shield,
      gracePeriod: AutoLockGracePeriod.fromSeconds(graceSeconds),
      auditLog: parsedLog,
    );
  }

  List<PrivacyAuditEntry> _decodeLog(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(PrivacyAuditEntry.fromJson)
          .toList(growable: false);
    } on FormatException catch (_) {
      return const [];
    }
  }

  Future<void> _recordEvent(PrivacyAuditEvent event) async {
    final entry = PrivacyAuditEntry(
      timestampUtc: DateTime.now().toUtc(),
      event: event,
    );
    final next = [entry, ...state.auditLog].take(_maxAuditEntries).toList(
          growable: false,
        );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _kAuditLog,
      jsonEncode(next.map((e) => e.toJson()).toList(growable: false)),
    );
    state = state.copyWith(auditLog: next);
  }

  Future<void> clearAuditLog() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kAuditLog);
    state = state.copyWith(auditLog: const []);
  }

  Future<void> recordFailedPinAttempt() =>
      _recordEvent(PrivacyAuditEvent.failedPin);

  static String hashPin(String pin) {
    return sha256.convert(utf8.encode('mihuu_pin_salt_$pin')).toString();
  }

  Future<void> setPin(String pin) async {
    final hash = hashPin(pin);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kPinHash, hash);
    state = state.copyWith(pinHash: hash, isLocked: false);
  }

  Future<void> disableLock() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kPinHash);
    await prefs.setBool(_kBiometric, false);
    state = state.copyWith(
      clearPin: true,
      biometricEnabled: false,
      isLocked: false,
    );
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kBiometric, enabled);
    state = state.copyWith(biometricEnabled: enabled);
  }

  Future<void> setPrivacyShieldEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kPrivacyShield, enabled);
    state = state.copyWith(privacyShieldEnabled: enabled);
  }

  Future<void> setGracePeriod(AutoLockGracePeriod period) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kGracePeriodSeconds, period.seconds);
    state = state.copyWith(gracePeriod: period);
  }

  bool verifyAndUnlock(String pin) {
    if (!state.isEnabled) {
      state = state.copyWith(isLocked: false);
      return true;
    }
    if (hashPin(pin) == state.pinHash) {
      state = state.copyWith(isLocked: false);
      _recordEvent(PrivacyAuditEvent.unlockedPin);
      return true;
    }
    return false;
  }

  void lock() {
    if (state.isEnabled && !state.isLocked) {
      state = state.copyWith(isLocked: true);
      _recordEvent(PrivacyAuditEvent.appLocked);
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    if (!state.biometricEnabled) return false;
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!supported && !canCheck) return false;
      final s = AppStrings.of(ref.read(userProfileProvider).language);
      final ok = await _localAuth.authenticate(
        localizedReason: s.appLockBiometricReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      if (ok) {
        state = state.copyWith(isLocked: false);
        await _recordEvent(PrivacyAuditEvent.unlockedBiometric);
      }
      return ok;
    } on Exception catch (_) {
      return false;
    }
  }
}

final appLockProvider = NotifierProvider<AppLockNotifier, AppLockState>(
  AppLockNotifier.new,
);
