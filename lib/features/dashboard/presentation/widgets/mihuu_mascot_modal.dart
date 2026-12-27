import 'dart:async';
import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/app_icon_service.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

RectTween mihuuMascotRectTween(Rect? begin, Rect? end) {
  return _BezierMascotRectTween(begin: begin, end: end);
}

class _BezierMascotRectTween extends RectTween {
  _BezierMascotRectTween({super.begin, super.end});

  @override
  Rect? lerp(double t) {
    final b = begin;
    final e = end;
    if (b == null || e == null) return super.lerp(t);
    final inv = 1.0 - t;
    final ctrlX = (b.center.dx + e.center.dx) * 0.5;
    final ctrlY = min(b.center.dy, e.center.dy) - 40.0;
    final cx = inv * inv * b.center.dx + 2 * inv * t * ctrlX + t * t * e.center.dx;
    final cy = inv * inv * b.center.dy + 2 * inv * t * ctrlY + t * t * e.center.dy;
    final w = b.width + (e.width - b.width) * t;
    final h = b.height + (e.height - b.height) * t;
    return Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
  }
}

MihuuMascotPetState _buildJumpPetState(
  double progress, {
  required bool isPush,
}) {
  final p = progress.clamp(0.0, 1.0);
  if (p <= 0.0 || p >= 1.0) {
    return const MihuuMascotPetState();
  }

  if (isPush) {
    // 0.0-0.2: focused & excited (dilated pupils, perked ears, gaze at target).
    // 0.2-0.65: mid-air (ears & whiskers swept back, tiny excited smile, tail trails).
    // 0.65-0.85: approach (gaze down at landing, whiskers forward).
    // 0.85-1.0: impact squint, then settle cleanly to idle at 1.0.
    double pupilDilation = 0.0;
    double earAngle = 0.0;
    double eyeClosure = 0.0;
    double whiskerForward = 0.0;
    double smileIntensity = 0.0;
    double furWave = 0.0;
    Offset look = Offset.zero;

    if (p < 0.20) {
      final t = p / 0.20;
      final s = sin(t * pi * 0.5);
      pupilDilation = s;
      earAngle = -0.14 * s;
      look = Offset(0.35 * s, 0.55 * s);
    } else if (p < 0.65) {
      final t = (p - 0.20) / 0.45;
      final arch = sin(t * pi);
      pupilDilation = 1.0 - 0.55 * t;
      earAngle = -0.14 * (1.0 - t) + 0.16 * arch;
      whiskerForward = -0.45 * arch;
      smileIntensity = 0.45 * arch;
      furWave = t;
      look = Offset(0.35 * (1.0 - t * 0.4), 0.55 * (1.0 - t * 0.2));
    } else if (p < 0.85) {
      final t = (p - 0.65) / 0.20;
      final s = sin(t * pi * 0.5);
      pupilDilation = 0.45 * (1.0 - s);
      earAngle = 0.06 * (1.0 - s);
      whiskerForward = 0.45 * s;
      smileIntensity = 0.20 * (1.0 - s);
      look = Offset(0.15 * (1.0 - s), 0.70 * s);
    } else {
      final t = (p - 0.85) / 0.15;
      final impact = sin(t * pi);
      eyeClosure = 0.62 * impact;
      whiskerForward = 0.25 * (1.0 - t);
      earAngle = 0.08 * impact;
    }

    return MihuuMascotPetState(
      eyeClosure: eyeClosure.clamp(0.0, 1.0),
      earAngle: earAngle,
      furWave: furWave,
      eyeLookOffset: look,
      pupilDilation: pupilDilation.clamp(0.0, 1.0),
      whiskerForward: whiskerForward,
      smileIntensity: smileIntensity.clamp(0.0, 1.0),
    );
  } else {
    // Returning to icon: relaxed and slightly reluctant.
    // 0.0-0.3: sleepy eyes, ears slightly down.
    // 0.3-0.8: eyes open again, gentle smile, waving tail.
    // 0.8-1.0: one slow blink, then idle at 1.0.
    double eyeClosure = 0.0;
    double earAngle = 0.0;
    double smileIntensity = 0.0;
    double furWave = 0.0;

    if (p < 0.30) {
      final t = p / 0.30;
      final s = sin(t * pi);
      eyeClosure = 0.38 * s;
      earAngle = 0.10 * s;
    } else if (p < 0.80) {
      final t = (p - 0.30) / 0.50;
      final s = sin(t * pi);
      smileIntensity = 0.55 * s;
      furWave = t;
    } else {
      final t = (p - 0.80) / 0.20;
      eyeClosure = sin(t * pi);
    }

    return MihuuMascotPetState(
      eyeClosure: eyeClosure.clamp(0.0, 1.0),
      earAngle: earAngle,
      furWave: furWave,
      smileIntensity: smileIntensity.clamp(0.0, 1.0),
    );
  }
}

Widget buildMihuuMascotFlightShuttle({
  required MihuuMascotCharacter character,
  required Animation<double> animation,
  required HeroFlightDirection flightDirection,
}) {
  final isPush = flightDirection == HeroFlightDirection.push;

  return AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final progress = isPush ? animation.value : 1.0 - animation.value;
      double sx = 1.0;
      double sy = 1.0;
      if (progress >= 0.85) {
        final sp = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);
        final impact = sin(sp * pi);
        sx = 1.0 + 0.06 * impact;
        sy = 1.0 - 0.06 * impact;
      }
      return Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()..scaleByDouble(sx, sy, 1.0, 1.0),
        child: FittedBox(
          fit: BoxFit.contain,
          child: MihuuAnimatedMascot(
            character: character,
            pose: MihuuMascotPose.peeking,
            size: 88,
            interactive: false,
            showIdleTail: true,
            petState: _buildJumpPetState(progress, isPush: isPush),
          ),
        ),
      );
    },
  );
}

Future<void> showMihuuMascotModal(BuildContext context) {
  final disableMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  if (!disableMotion) {
    HapticFeedback.selectionClick();
  }
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 600),
      reverseTransitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            type: MaterialType.transparency,
            child: _MihuuMascotModal(),
          ),
        );
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    ),
  );
}

class _MihuuMascotModal extends ConsumerStatefulWidget {
  const _MihuuMascotModal();

  @override
  ConsumerState<_MihuuMascotModal> createState() => _MihuuMascotModalState();
}

class _MihuuMascotModalState extends ConsumerState<_MihuuMascotModal>
    with TickerProviderStateMixin {
  static const List<String> _idleFacesId = [
    '•w•  Elus aku dong',
    '•w•  Halo, teman!',
  ];

  static const List<String> _idleFacesEn = [
    '•w•  Pet me please',
    '•w•  Hello, friend!',
  ];

  late final TextEditingController _nameController;
  late final AnimationController _heartController;
  late final AnimationController _petController;
  late final AnimationController _petStageController;
  late final AnimationController _furWaveController;
  late final AnimationController _postBlinkController;
  late final AnimationController _tongueController;
  late final AnimationController _kneadController;
  late final AnimationController _idleBlinkController;
  late final AnimationController _earTwitchController;
  late final AnimationController _landingController;

  final List<_ModalHeartParticle> _hearts = [];
  final Random _random = Random();

  Timer? _resetFaceTimer;
  Timer? _tongueTimer;
  Timer? _idleBlinkTimer;
  Timer? _idleEarTimer;
  Timer? _landingTimer;
  bool _isPetting = false;
  bool _isPurring = false;
  bool _stage3HapticPlayed = false;
  double _dragOffset = 0.0;
  Offset _pointerOffset = Offset.zero;
  bool _isChinScratch = false;
  double _twitchSide = 0.0;
  DateTime _lastStrokeAt = DateTime.fromMillisecondsSinceEpoch(0);
  final double _headShake = 0.0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(userProfileProvider).nickname,
    );
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _petController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _petStageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..addListener(() {
        if (mounted) setState(() {});
        if (_isPetting &&
            !_stage3HapticPlayed &&
            _petStageController.value >= 0.80) {
          _stage3HapticPlayed = true;
          _triggerStage3Purr();
        }
      });
    _furWaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _postBlinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _tongueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _kneadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _idleBlinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _earTwitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _landingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..addListener(() {
        if (mounted) setState(() {});
      });

    _scheduleNextIdleBlink();
    _scheduleNextIdleEarTwitch();
    _landingTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _isPetting) return;
      _landingController.forward(from: 0.0).whenComplete(() {
        if (mounted) _landingController.value = 0.0;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      mihuuMascotModalOpen.value = true;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mihuuMascotModalOpen.value) {
        mihuuMascotModalOpen.value = false;
      }
    });
    _resetFaceTimer?.cancel();
    _tongueTimer?.cancel();
    _idleBlinkTimer?.cancel();
    _idleEarTimer?.cancel();
    _landingTimer?.cancel();
    _heartController.dispose();
    _petController.dispose();
    _petStageController.dispose();
    _furWaveController.dispose();
    _postBlinkController.dispose();
    _tongueController.dispose();
    _kneadController.dispose();
    _idleBlinkController.dispose();
    _earTwitchController.dispose();
    _landingController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _scheduleNextIdleBlink() {
    _idleBlinkTimer?.cancel();
    final delayMs = 3000 + _random.nextInt(3001);
    _idleBlinkTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      if (!_isPetting && _petStageController.value < 0.05) {
        _idleBlinkController.forward(from: 0.0).whenComplete(() {
          if (mounted) _idleBlinkController.value = 0.0;
        });
      }
      _scheduleNextIdleBlink();
    });
  }

  void _scheduleNextIdleEarTwitch() {
    _idleEarTimer?.cancel();
    final delayMs = 4500 + _random.nextInt(4500);
    _idleEarTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      if (!_isPetting) {
        _twitchSide = _random.nextBool() ? -1.0 : 1.0;
        _earTwitchController.forward(from: 0.0).whenComplete(() {
          if (mounted) _earTwitchController.value = 0.0;
        });
      }
      _scheduleNextIdleEarTwitch();
    });
  }

  void _triggerEarTwitch(double side) {
    _twitchSide = side;
    if (!_earTwitchController.isAnimating) {
      _earTwitchController.forward(from: 0.0).whenComplete(() {
        if (mounted) _earTwitchController.value = 0.0;
      });
    }
  }

  void _triggerStage3Purr() {
    final isZen = ref.read(userProfileProvider).zenModeEnabled;
    final disableMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;
    if (!_isPurring) {
      _isPurring = true;
      unawaited(
        ref.read(soundEffectsServiceProvider).playSoftMeow(
              enabled: soundEnabled,
            ),
      );
      if (!isZen && !disableMotion) {
        unawaited(_playPurrHapticPattern());
      } else {
        _isPurring = false;
      }
    }
  }

  void _updatePointer(Offset localPos, Size cardSize) {
    if (cardSize.width <= 0 || cardSize.height <= 0) return;
    final dx = ((localPos.dx / cardSize.width) * 2.0 - 1.0).clamp(-1.0, 1.0);
    final dy = ((localPos.dy / cardSize.height) * 2.0 - 1.0).clamp(-1.0, 1.0);
    setState(() {
      _pointerOffset = Offset(dx, dy);
      _isChinScratch = dy > 0.25;
    });
    if (dy < -0.35 && dx.abs() > 0.25) {
      _triggerEarTwitch(dx < 0 ? -1.0 : 1.0);
    }
  }

  void _startPet(Offset localPos, Size cardSize) {
    _landingTimer?.cancel();
    if (_landingController.value > 0) {
      _landingController
        ..stop()
        ..value = 0.0;
    }
    _updatePointer(localPos, cardSize);
    _resetFaceTimer?.cancel();
    final isBear = MihuuDesignSystem.of(context).mascotCharacter ==
        MihuuMascotCharacter.bear;
    if (!_isPetting) {
      setState(() => _isPetting = true);
      _stage3HapticPlayed = false;
      _petStageController.duration = Duration(milliseconds: isBear ? 3200 : 2500);
      final spring = isBear
          ? const SpringDescription(mass: 1.4, stiffness: 130.0, damping: 18.0)
          : const SpringDescription(mass: 1.0, stiffness: 180.0, damping: 18.0);
      _petController.animateWith(
        SpringSimulation(spring, _petController.value, 1.0, 0.0),
      );
      _petStageController.forward(from: _petStageController.value);
      _kneadController.repeat();
    }
    _furWaveController.forward(from: 0.0);
    _spawnHearts();

    if (isBear && _tongueController.isDismissed) {
      _tongueTimer?.cancel();
      _tongueTimer = Timer(const Duration(milliseconds: 350), () {
        if (mounted && _isPetting) {
          _tongueController.forward(from: 0.0).whenComplete(() {
            if (mounted) _tongueController.reverse();
          });
        }
      });
    }
  }

  void _endPet() {
    if (!_isPetting) return;
    _kneadController.stop();
    setState(() {
      _isPetting = false;
      _isChinScratch = false;
      _stage3HapticPlayed = false;
    });
    final isBear = MihuuDesignSystem.of(context).mascotCharacter ==
        MihuuMascotCharacter.bear;
    final spring = isBear
        ? const SpringDescription(mass: 1.4, stiffness: 110.0, damping: 16.0)
        : const SpringDescription(mass: 1.0, stiffness: 140.0, damping: 16.0);
    _petController.animateWith(
      SpringSimulation(spring, _petController.value, 0.0, 0.0),
    );
    _petStageController.reverse();
    _postBlinkController.forward(from: 0.0).whenComplete(() {
      if (mounted) _postBlinkController.value = 0.0;
    });
  }

  Future<void> _playPurrHapticPattern() async {
    const delays = [0, 75, 60, 90, 60, 75];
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
          6,
          (i) => _ModalHeartParticle(
            dx: (_random.nextDouble() - 0.5) * 90,
            speed: 0.75 + _random.nextDouble() * 0.55,
            size: 14.0 + _random.nextDouble() * 8.0,
          ),
        ),
      );
    _heartController.forward(from: 0);
  }

  void _onStrokeUpdate(DragUpdateDetails details, Size cardSize) {
    _updatePointer(details.localPosition, cardSize);
    final now = DateTime.now();
    if (now.difference(_lastStrokeAt).inMilliseconds > 170) {
      _lastStrokeAt = now;
      _startPet(details.localPosition, cardSize);
    }
  }

  Future<void> _saveName() async {
    final trimmed = _nameController.text.trim();
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    await ref.read(userProfileProvider.notifier).setNickname(trimmed);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    showMihuuToast(
      context,
      isEn ? 'Name saved!' : 'Nama berhasil disimpan!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final profile = ref.watch(userProfileProvider);
    final appTheme = ref.watch(appThemeProvider);
    final isEn = profile.language == AppLanguage.en;
    final isZen = profile.zenModeEnabled;
    final hasMascot = ds.mascotCharacter != MihuuMascotCharacter.none;
    final selectedIcon = hasMascot
        ? null
        : mihuuAppIconOptions.firstWhere(
            (option) => option.key == profile.appIconKey,
            orElse: () => mihuuAppIconOptions.first,
          );
    final t = _heartController.value;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final postBlink = _postBlinkController.value > 0
        ? sin(_postBlinkController.value * pi)
        : 0.0;
    final idleBlink = _idleBlinkController.value > 0
        ? sin(_idleBlinkController.value * pi)
        : 0.0;
    final earTwitch = _earTwitchController.value > 0
        ? sin(_earTwitchController.value * pi * 2) * 0.22
        : 0.0;
    final landingPulse = _landingController.value > 0
        ? sin(_landingController.value * pi)
        : 0.0;
    final petValue = _petController.value.clamp(0.0, 1.0);
    final stage = _petStageController.value.clamp(0.0, 1.0);

    // Stage 1 (0.0-0.20): pupil dilates, ears perk up, eyes track finger.
    final stage1 = (stage / 0.20).clamp(0.0, 1.0);
    // Stage 2 (0.20-0.80): half-closed eyelids, push toward finger, whiskers & blush.
    final stage2 = ((stage - 0.20) / 0.60).clamp(0.0, 1.0);
    // Stage 3 (0.80-1.00): curved `^ ^` eyes, smile, relaxed ears, kneading, purr.
    final stage3 = ((stage - 0.80) / 0.20).clamp(0.0, 1.0);

    final targetEyeClosure = stage2 * 0.55 + stage3 * 0.45;
    final earAngle = -0.08 * stage1 * (1.0 - stage3) + 0.08 * stage3;
    final furWave = _furWaveController.value;
    final furHeight = (furWave > 0 && furWave < 1)
        ? sin(furWave * pi)
        : stage3 * 0.35;
    final petState = MihuuMascotPetState(
      isPetting: _isPetting,
      petIntensity: (petValue * (0.35 + 0.65 * stage2)).clamp(0.0, 1.0),
      eyeClosure: max(max(max(targetEyeClosure, postBlink), idleBlink), landingPulse).clamp(0.0, 1.0),
      earAngle: earAngle,
      earTwitchLeft: _twitchSide < 0 ? earTwitch : 0.0,
      earTwitchRight: _twitchSide > 0 ? earTwitch : 0.0,
      furHeight: furHeight.clamp(0.0, 1.0),
      pointerOffset: _pointerOffset,
      eyeLookOffset: _isPetting ? _pointerOffset : Offset.zero,
      isChinScratch: _isChinScratch,
      furWave: furWave,
      kneadPhase: _kneadController.value * pi * 2,
      kneadIntensity: stage3,
      postPetBlink: postBlink,
      headShake: _headShake,
      sniffPhase: _kneadController.value * pi * 6,
      tongueOut: _tongueController.value,
      pupilDilation: stage1 * (1.0 - stage2 * 0.5),
      blushIntensity: max(stage2, landingPulse * 0.85).clamp(0.0, 1.0),
      whiskerForward: stage2,
      smileIntensity: stage3,
    );

    final faceText = stage >= 0.80
        ? 'purrr~'
        : (isEn ? _idleFacesEn : _idleFacesId)[isZen ? 1 : 0];

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 0 || _dragOffset > 0) {
            setState(() {
              _dragOffset = (_dragOffset + details.delta.dy).clamp(0.0, 260.0);
            });
          }
        },
        onVerticalDragEnd: (details) {
          if (_dragOffset > 90 ||
              (details.primaryVelocity ?? 0) > 650) {
            Navigator.of(context).pop();
          } else {
            setState(() => _dragOffset = 0.0);
          }
        },
        child: Transform.translate(
          offset: Offset(0, _dragOffset),
          child: Container(
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: isDark ? 0.5 : 0.7),
              width: 1,
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardSize = Size(constraints.maxWidth, 162);
                      return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) =>
                              _startPet(d.localPosition, cardSize),
                          onTapUp: (_) => _endPet(),
                          onTapCancel: _endPet,
                          onPanStart: (d) =>
                              _startPet(d.localPosition, cardSize),
                          onPanUpdate: (d) =>
                              _onStrokeUpdate(d, cardSize),
                          onPanEnd: (_) => _endPet(),
                          onPanCancel: _endPet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Color.alphaBlend(
                                ds.decorationPrimary.withValues(
                                  alpha: isDark ? 0.16 : 0.22,
                                ),
                                ds.cardBackground,
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.2),
                              ),
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 88,
                                      child: Center(
                                        child: hasMascot
                                            ? Hero(
                                                tag: 'maskot',
                                                createRectTween:
                                                    mihuuMascotRectTween,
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
                                                  flightDirection:
                                                      flightDirection,
                                                ),
                                                child: MihuuAnimatedMascot(
                                                  character: ds.mascotCharacter,
                                                  pose: MihuuMascotPose.peeking,
                                                  size: 88,
                                                  interactive: false,
                                                  showIdleTail: true,
                                                  petState: petState,
                                                ),
                                              )
                                            : Container(
                                                width: 82,
                                                height: 82,
                                                decoration: BoxDecoration(
                                                  color: Color(
                                                    selectedIcon!.backgroundHex,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  border: Border.all(
                                                    color: theme
                                                        .colorScheme.primary
                                                        .withValues(alpha: 0.25),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(22),
                                                  child: Image.asset(
                                                    selectedIcon.assetPath ??
                                                        'assets/images/app_icon.jpg',
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _isPetting
                                            ? theme.colorScheme.primary
                                                .withValues(alpha: 0.16)
                                            : ds.cardBackground
                                                .withValues(alpha: 0.8),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        faceText,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: _isPetting
                                              ? theme.colorScheme.primary
                                              : theme
                                                  .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (t > 0 && t < 1)
                                  for (final heart in _hearts)
                                    Positioned(
                                      top: 40 - (t * 68 * heart.speed),
                                      left: MediaQuery.sizeOf(context).width *
                                              0.4 -
                                          20 +
                                          heart.dx * t,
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
                          ),
                        );
                    },
                  ),
                const SizedBox(height: 18),
                Text(
                  isEn ? 'Nickname' : 'Nama Panggilan',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveName(),
                        decoration: InputDecoration(
                          hintText: isEn ? 'Your name...' : 'Nama kamu...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          filled: true,
                          fillColor: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: isDark ? 0.35 : 0.55),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    MihuuButton(
                      onPressed: _saveName,
                      label: isEn ? 'Save' : 'Simpan',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(userProfileProvider.notifier)
                        .setZenModeEnabled(!isZen);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isZen
                          ? theme.colorScheme.primary.withValues(alpha: 0.12)
                          : theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: isDark ? 0.25 : 0.45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isZen
                            ? theme.colorScheme.primary.withValues(alpha: 0.35)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.moonStar,
                          size: 18,
                          color: isZen
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn ? 'Calm Mode' : 'Mode Tenang',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                isZen
                                    ? (isEn ? 'Active' : 'Aktif')
                                    : (isEn ? 'Off' : 'Nonaktif'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isZen
                              ? LucideIcons.toggleRight
                              : LucideIcons.toggleLeft,
                          size: 26,
                          color: isZen
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isEn ? 'Theme' : 'Tema',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final mode in MihuuAppearanceMode.values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(appThemeProvider.notifier)
                                  .selectAppearanceMode(mode);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: appTheme.appearanceMode == mode
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.surfaceContainerHighest
                                        .withValues(alpha: isDark ? 0.3 : 0.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                mode.displayName,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: appTheme.appearanceMode == mode
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: MihuuThemePreset.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final preset = MihuuThemePreset.values[index];
                      final selected = appTheme.activePreset == preset;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref
                              .read(appThemeProvider.notifier)
                              .selectPreset(preset);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: isDark ? 0.3 : 0.5),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            preset.displayName,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
        ),
      ),
    );
  }
}

class _ModalHeartParticle {
  const _ModalHeartParticle({
    required this.dx,
    required this.speed,
    required this.size,
  });

  final double dx;
  final double speed;
  final double size;
}
