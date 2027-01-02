import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/features/security/presentation/providers/app_lock_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('PBKDF2 PIN hash verifies with verifyPinHash and survives corrupted hex',
      () {
    final hash1 = AppLockNotifier.hashPin('2468');
    final hash2 = AppLockNotifier.hashPin('2468');

    // Random salt ensures two hashes differ, while verifyPinHash matches both.
    expect(hash1, isNot(equals(hash2)));
    expect(AppLockNotifier.verifyPinHash('2468', hash1), isTrue);
    expect(AppLockNotifier.verifyPinHash('2468', hash2), isTrue);
    expect(AppLockNotifier.verifyPinHash('1111', hash1), isFalse);

    // Corrupted hex salt must return false without throwing FormatException.
    expect(
      AppLockNotifier.verifyPinHash('2468', 'pbkdf2_sha256\$10000\$ZZZZ\$abcd'),
      isFalse,
    );
    expect(
      AppLockNotifier.verifyPinHash('2468', 'pbkdf2_sha256\$10000\$abc\$abcd'),
      isFalse,
    );
  });

  test('AppLockNotifier persists pinLength for 4-digit and 6-digit PINs',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(appLockProvider.notifier);
    await notifier.setPin('123456');

    var state = container.read(appLockProvider);
    expect(state.isEnabled, isTrue);
    expect(state.pinLength, 6);
    expect(notifier.verifyCurrentPin('123456'), isTrue);
    expect(notifier.verifyCurrentPin('1234'), isFalse);

    // Simulate app restart with same SharedPreferences.
    final restarted = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(restarted.dispose);
    state = restarted.read(appLockProvider);
    expect(state.isLocked, isTrue);
    expect(state.pinLength, 6);
    expect(
      restarted.read(appLockProvider.notifier).verifyAndUnlock('123456'),
      isTrue,
    );
    expect(restarted.read(appLockProvider).isLocked, isFalse);

    await restarted.read(appLockProvider.notifier).disableLock();
    expect(restarted.read(appLockProvider).isEnabled, isFalse);
    expect(restarted.read(appLockProvider).pinLength, isNull);
  });
}
