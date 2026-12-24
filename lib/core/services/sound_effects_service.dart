import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'feedback_config.dart';

/// Plays subtle offline sound effects (via native Android AudioTrack synthesis
/// with graceful fallback to system sound + haptics) respecting per-component
/// customization and master mute settings.
class SoundEffectsService {
  const SoundEffectsService();

  static const _channel = MethodChannel('com.perdi.mihuu/sound');

  Future<void> playHaptic(HapticStrength strength) async {
    switch (strength) {
      case HapticStrength.off:
        return;
      case HapticStrength.selection:
        await HapticFeedback.selectionClick();
      case HapticStrength.light:
        await HapticFeedback.lightImpact();
      case HapticStrength.medium:
        await HapticFeedback.mediumImpact();
      case HapticStrength.heavy:
        await HapticFeedback.heavyImpact();
    }
  }

  Future<void> playSound(FeedbackSound sound) async {
    if (sound == FeedbackSound.off) return;
    final method = switch (sound) {
      FeedbackSound.off => '',
      FeedbackSound.softTick => 'playSoftTick',
      FeedbackSound.pop => 'playPop',
      FeedbackSound.chime => 'playChime',
      FeedbackSound.woodTap => 'playWoodTap',
      FeedbackSound.coin => 'playCoin',
      FeedbackSound.meow => 'playMeow',
      FeedbackSound.celebration => 'playCelebration',
      FeedbackSound.whoosh => 'playWhoosh',
    };
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      await SystemSound.play(
        sound == FeedbackSound.celebration
            ? SystemSoundType.alert
            : SystemSoundType.click,
      );
    } on PlatformException {
      await SystemSound.play(
        sound == FeedbackSound.celebration
            ? SystemSoundType.alert
            : SystemSoundType.click,
      );
    }
  }

  Future<void> playFeedback(
    FeedbackComponent component,
    FeedbackConfig config,
  ) async {
    final setting = config.settingFor(component);
    if (config.masterHapticEnabled && setting.haptic != HapticStrength.off) {
      await playHaptic(setting.haptic);
    }
    if (config.masterSoundEnabled && setting.sound != FeedbackSound.off) {
      await playSound(setting.sound);
    }
  }

  Future<void> preview({
    required HapticStrength haptic,
    required FeedbackSound sound,
  }) async {
    if (haptic != HapticStrength.off) {
      await playHaptic(haptic);
    }
    if (sound != FeedbackSound.off) {
      await playSound(sound);
    }
  }

  Future<void> playCoinCling({required bool enabled}) async {
    if (!enabled) return;
    await playHaptic(HapticStrength.light);
    await playSound(FeedbackSound.coin);
  }

  Future<void> playSoftMeow({required bool enabled}) async {
    if (!enabled) return;
    await playHaptic(HapticStrength.selection);
    await playSound(FeedbackSound.meow);
  }

  Future<void> playGoalCelebration({required bool enabled}) async {
    if (!enabled) return;
    await playHaptic(HapticStrength.medium);
    await playSound(FeedbackSound.celebration);
  }
}

final soundEffectsServiceProvider = Provider<SoundEffectsService>((ref) {
  return const SoundEffectsService();
});
