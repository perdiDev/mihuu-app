import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays subtle offline sound effects (via native Android ToneGenerator/AudioTrack
/// with graceful fallback to system sound + haptics) respecting the mute setting.
class SoundEffectsService {
  const SoundEffectsService();

  static const _channel = MethodChannel('com.perdi.mihuu/sound');

  Future<void> playCoinCling({required bool enabled}) async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
    try {
      await _channel.invokeMethod<void>('playCoin');
    } on MissingPluginException {
      await SystemSound.play(SystemSoundType.click);
    } on PlatformException {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> playSoftMeow({required bool enabled}) async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
    try {
      await _channel.invokeMethod<void>('playMeow');
    } on MissingPluginException {
      await SystemSound.play(SystemSoundType.click);
    } on PlatformException {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> playGoalCelebration({required bool enabled}) async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
    try {
      await _channel.invokeMethod<void>('playCelebration');
    } on MissingPluginException {
      await SystemSound.play(SystemSoundType.alert);
    } on PlatformException {
      await SystemSound.play(SystemSoundType.alert);
    }
  }
}

final soundEffectsServiceProvider = Provider<SoundEffectsService>((ref) {
  return const SoundEffectsService();
});
