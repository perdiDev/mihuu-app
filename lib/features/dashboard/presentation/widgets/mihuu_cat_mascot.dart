import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/app_icon_service.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import 'mihuu_mascot_modal.dart';

class MihuuCatMascotButton extends ConsumerStatefulWidget {
  const MihuuCatMascotButton({super.key});

  @override
  ConsumerState<MihuuCatMascotButton> createState() =>
      _MihuuCatMascotButtonState();
}

class _MihuuCatMascotButtonState extends ConsumerState<MihuuCatMascotButton>
    with SingleTickerProviderStateMixin {
  static const List<String> _messages = [
    'Prrr... Makasih sudah dielus! Dompetmu ikut tenang hari ini.',
    'Meong~ Jangan lupa minum air putih & catat jajan kecil ya.',
    'Kamu hebat banget sudah konsisten merawat keuanganmu!',
    'Prrr... Pelan-pelan saja, yang penting arahnya ke depan.',
    'Mihuu bangga sama kamu! Tetap santai dan hemat secukupnya ya.',
    'Elus lagi dong~ Prrr... Hari ini semoga banyak rezeki!',
    'Ingat: tahan 24 jam dulu kalau lihat diskonan yang bikin goyah.',
  ];

  static const List<String> _messagesEn = [
    'Prrr... Thanks for the pets! Your wallet feels calmer today.',
    'Meow~ Remember to drink water and log small treats.',
    'You are doing great staying consistent with your finances!',
    'Prrr... Take it slow, what matters is moving forward.',
    'Mihuu is proud of you! Stay relaxed and save comfortably.',
    'Pet me again~ Prrr... Wishing you lots of luck today!',
    'Remember: wait 24 hours before buying a tempting discount.',
  ];

  late final AnimationController _heartController;
  final List<_HeartParticle> _hearts = [];
  final Random _random = Random();
  bool _isPurring = false;
  DateTime _lastToastAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastStrokeHapticAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _openMascotModal() {
    showMihuuMascotModal(context);
  }

  Future<void> _triggerPurr({bool showQuote = true}) async {
    _spawnHearts();
    final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;

    if (!_isPurring) {
      _isPurring = true;
      unawaited(
        ref.read(soundEffectsServiceProvider).playSoftMeow(enabled: soundEnabled),
      );
      unawaited(_playPurrHapticPattern());
    }

    if (showQuote) {
      final now = DateTime.now();
      if (now.difference(_lastToastAt).inMilliseconds > 1800 && mounted) {
        _lastToastAt = now;
        final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
        final list = isEn ? _messagesEn : _messages;
        final msg =
            list[(now.day + _random.nextInt(list.length)) % list.length];
        showMihuuToast(context, msg);
      }
    }
  }

  Future<void> _playPurrHapticPattern() async {
    // Soft purring rhythm mimicking a cat's low-frequency purr.
    const delays = [0, 70, 55, 85, 55, 70, 110, 60, 60];
    for (final d in delays) {
      if (d > 0) await Future<void>.delayed(Duration(milliseconds: d));
      if (!mounted) break;
      await HapticFeedback.selectionClick();
    }
    _isPurring = false;
  }

  void _spawnHearts() {
    _hearts
      ..clear()
      ..addAll(
        List.generate(
          5,
          (i) => _HeartParticle(
            dx: (_random.nextDouble() - 0.5) * 34,
            speed: 0.7 + _random.nextDouble() * 0.6,
            size: 10.0 + _random.nextDouble() * 6.0,
          ),
        ),
      );
    _heartController.forward(from: 0);
  }

  void _onStrokeUpdate(DragUpdateDetails details) {
    final now = DateTime.now();
    if (now.difference(_lastStrokeHapticAt).inMilliseconds > 140) {
      _lastStrokeHapticAt = now;
      HapticFeedback.selectionClick();
      _triggerPurr(showQuote: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasMascot = ds.mascotCharacter != MihuuMascotCharacter.none;
    final appIconKey = hasMascot
        ? null
        : ref.watch(userProfileProvider.select((s) => s.appIconKey));
    final selectedIcon = hasMascot
        ? null
        : mihuuAppIconOptions.firstWhere(
            (option) => option.key == appIconKey,
            orElse: () => mihuuAppIconOptions.first,
          );
    final t = _heartController.value;

    final badgeColor = hasMascot
        ? Color.alphaBlend(
            ds.decorationPrimary.withValues(alpha: isDark ? 0.18 : 0.24),
            ds.cardBackground,
          )
        : Color(selectedIcon!.backgroundHex);

    return GestureDetector(
      onTap: _openMascotModal,
      onHorizontalDragUpdate: _onStrokeUpdate,
      onHorizontalDragEnd: (_) => _triggerPurr(showQuote: true),
      onVerticalDragUpdate: _onStrokeUpdate,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedScale(
            scale: t > 0 && t < 0.25 ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 140),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: theme.colorScheme.primary
                      .withValues(alpha: hasMascot ? 0.28 : 0.22),
                  width: 1.2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: hasMascot
                    ? Center(
                        child: Hero(
                          tag: 'maskot',
                          createRectTween: mihuuMascotRectTween,
                          flightShuttleBuilder: (
                            flightContext,
                            animation,
                            flightDirection,
                            fromHeroContext,
                            toHeroContext,
                          ) =>
                              buildMihuuMascotFlightShuttle(
                            character: ds.mascotCharacter,
                            animation: animation,
                            flightDirection: flightDirection,
                          ),
                          child: MihuuAnimatedMascot(
                            character: ds.mascotCharacter,
                            pose: MihuuMascotPose.miniBadge,
                            size: 30,
                            interactive: false,
                          ),
                        ),
                      )
                    : Image.asset(
                        selectedIcon!.assetPath ?? 'assets/images/app_icon.jpg',
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
              ),
            ),
          ),
          if (t > 0 && t < 1)
            for (final heart in _hearts)
              Positioned(
                top: 4 - (t * 46 * heart.speed),
                left: 14 + heart.dx * t,
                child: Opacity(
                  opacity: (1 - t).clamp(0.0, 1.0),
                  child: Icon(
                    LucideIcons.heart,
                    size: heart.size,
                    color: const Color(0xFFE86A8D),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _HeartParticle {
  const _HeartParticle({
    required this.dx,
    required this.speed,
    required this.size,
  });

  final double dx;
  final double speed;
  final double size;
}
