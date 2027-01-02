import 'dart:convert';
import 'dart:math';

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
    this.pinLength,
    this.biometricEnabled = false,
    this.isLocked = false,
    this.privacyShieldEnabled = true,
    this.gracePeriod = AutoLockGracePeriod.immediate,
    this.auditLog = const [],
  });

  final String? pinHash;
  final int? pinLength;
  final bool biometricEnabled;
  final bool isLocked;
  final bool privacyShieldEnabled;
  final AutoLockGracePeriod gracePeriod;
  final List<PrivacyAuditEntry> auditLog;

  bool get isEnabled => pinHash != null && pinHash!.isNotEmpty;

  AppLockState copyWith({
    String? pinHash,
    int? pinLength,
    bool clearPin = false,
    bool? biometricEnabled,
    bool? isLocked,
    bool? privacyShieldEnabled,
    AutoLockGracePeriod? gracePeriod,
    List<PrivacyAuditEntry>? auditLog,
  }) {
    return AppLockState(
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      pinLength: clearPin ? null : (pinLength ?? this.pinLength),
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
  static const _kPinLength = 'mihuu_lock_pin_length';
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
    final storedLen = prefs.getInt(_kPinLength);
    final bio = prefs.getBool(_kBiometric) ?? false;
    final shield = prefs.getBool(_kPrivacyShield) ?? true;
    final graceSeconds = prefs.getInt(_kGracePeriodSeconds) ?? 0;
    final enabled = hash != null && hash.isNotEmpty;
    final rawLog = prefs.getString(_kAuditLog);
    final parsedLog = _decodeLog(rawLog);
    return AppLockState(
      pinHash: hash,
      pinLength: (storedLen == 4 || storedLen == 6) ? storedLen : null,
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

  static const String _pbkdf2Prefix = 'pbkdf2_sha256';
  static const int _pbkdf2Iterations = 10000;
  static const int _saltLengthBytes = 16;

  static String _bytesToHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final b in bytes) {
      buffer.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static List<int>? _tryHexToBytes(String hex) {
    if (hex.isEmpty || hex.length.isOdd) return null;
    final result = <int>[];
    for (var i = 0; i < hex.length; i += 2) {
      final value = int.tryParse(hex.substring(i, i + 2), radix: 16);
      if (value == null) return null;
      result.add(value);
    }
    return result;
  }

  static List<int> _pbkdf2Sha256Block(
    List<int> password,
    List<int> salt,
    int iterations,
  ) {
    final hmac = Hmac(sha256, password);
    final saltWithIndex = <int>[...salt, 0, 0, 0, 1];
    var u = hmac.convert(saltWithIndex).bytes;
    final out = List<int>.from(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < out.length; j++) {
        out[j] ^= u[j];
      }
    }
    return out;
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String _legacyHashPin(String pin) {
    return sha256.convert(utf8.encode('mihuu_pin_salt_$pin')).toString();
  }

  static String hashPin(
    String pin, {
    String? saltHex,
    int iterations = _pbkdf2Iterations,
  }) {
    final List<int> salt;
    if (saltHex != null) {
      final parsed = _tryHexToBytes(saltHex);
      if (parsed == null) {
        throw const FormatException('Invalid hex salt');
      }
      salt = parsed;
    } else {
      final rng = Random.secure();
      salt = List<int>.generate(_saltLengthBytes, (_) => rng.nextInt(256));
    }
    final derived = _pbkdf2Sha256Block(utf8.encode(pin), salt, iterations);
    return '$_pbkdf2Prefix\$$iterations\$${_bytesToHex(salt)}\$${_bytesToHex(derived)}';
  }

  static bool verifyPinHash(String pin, String storedHash) {
    if (storedHash.startsWith('$_pbkdf2Prefix\$')) {
      final parts = storedHash.split('\$');
      if (parts.length != 4) return false;
      final iterations = int.tryParse(parts[1]);
      if (iterations == null || iterations <= 0) return false;
      if (_tryHexToBytes(parts[2]) == null) return false;
      final candidate = hashPin(pin, saltHex: parts[2], iterations: iterations);
      return _constantTimeEquals(candidate, storedHash);
    }
    return _constantTimeEquals(_legacyHashPin(pin), storedHash);
  }

  bool verifyCurrentPin(String pin) {
    final currentHash = state.pinHash;
    if (currentHash == null || currentHash.isEmpty) return false;
    return verifyPinHash(pin, currentHash);
  }

  Future<void> setPin(String pin) async {
    final hash = hashPin(pin);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kPinHash, hash);
    await prefs.setInt(_kPinLength, pin.length);
    state = state.copyWith(
      pinHash: hash,
      pinLength: pin.length,
      isLocked: false,
    );
  }

  Future<void> disableLock() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kPinHash);
    await prefs.remove(_kPinLength);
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
    final currentHash = state.pinHash;
    if (currentHash != null && verifyPinHash(pin, currentHash)) {
      state = state.copyWith(isLocked: false, pinLength: pin.length);
      if (!currentHash.startsWith('$_pbkdf2Prefix\$')) {
        // Transparently upgrade legacy static-salt SHA-256 hash to PBKDF2.
        setPin(pin);
      } else if (ref.read(sharedPreferencesProvider).getInt(_kPinLength) ==
          null) {
        ref.read(sharedPreferencesProvider).setInt(_kPinLength, pin.length);
      }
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
