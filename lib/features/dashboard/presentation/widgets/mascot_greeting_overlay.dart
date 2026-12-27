import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import 'mascot_greeting_messages.dart';
import 'mihuu_mascot_modal.dart';

/// Shows a one-time cold-start mascot greeting overlay using the existing
/// `'maskot'` Hero transition so the character jumps from the header icon
/// to the center of the screen and back on dismissal.
class MascotGreetingOverlay {
  MascotGreetingOverlay._();

  static bool _hasShownThisSession = false;

  static bool get hasShownThisSession => _hasShownThisSession;

  @visibleForTesting
  static void resetForTesting() {
    _hasShownThisSession = false;
  }

  static Future<void> showIfEligible(
    BuildContext context, {
    required MihuuMascotCharacter character,
    required bool zenModeEnabled,
    required bool isLocked,
    String? nickname,
  }) async {
    if (_hasShownThisSession) return;
    if (character == MihuuMascotCharacter.none) return;
    if (zenModeEnabled) return;
    if (isLocked) return;

    _hasShownThisSession = true;

    final message = MascotGreetingMessages.pick(
      now: DateTime.now(),
      nickname: nickname,
    );

    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.36),
        barrierLabel: 'Tutup sapaan',
        transitionDuration: const Duration(milliseconds: 560),
        reverseTransitionDuration: const Duration(milliseconds: 460),
        pageBuilder: (routeContext, animation, secondaryAnimation) {
          return _MascotGreetingRoutePage(
            character: character,
            greetingText: message,
            routeAnimation: animation,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: fade,
            child: child,
          );
        },
      ),
    );
  }
}

class _MascotGreetingRoutePage extends ConsumerStatefulWidget {
  const _MascotGreetingRoutePage({
    required this.character,
    required this.greetingText,
    required this.routeAnimation,
  });

  final MihuuMascotCharacter character;
  final String greetingText;
  final Animation<double> routeAnimation;

  @override
  ConsumerState<_MascotGreetingRoutePage> createState() =>
      _MascotGreetingRoutePageState();
}

enum _GreetingMood { morning, daytime, night }

class _MascotGreetingRoutePageState
    extends ConsumerState<_MascotGreetingRoutePage>
    with TickerProviderStateMixin {
  late final _GreetingMood _mood;
  late final AnimationController _bubbleController;
  late final AnimationController _surpriseController;
  late final AnimationController _burstController;
  late final AnimationController _ambientController;
  late final AnimationController _afterglowController;
  late final AnimationController _hopController;
  late final Animation<double> _bubbleScale;
  late final Animation<double> _bubbleOpacity;

  final math.Random _random = math.Random();
  int _idleEvent = 0;
  double _lastAmbientValue = 0.0;

  Timer? _purrHapticTimer;
  bool _isPetting = false;
  bool _isClosing = false;
  bool _burstFired = false;
  MihuuMascotPetState _petState = const MihuuMascotPetState();

  double get _baseEyeClosure => switch (_mood) {
        _GreetingMood.morning => 0.0,
        _GreetingMood.daytime => 0.0,
        _GreetingMood.night => 0.12,
      };

  double get _baseSmile => switch (_mood) {
        _GreetingMood.morning => 0.92,
        _GreetingMood.daytime => 0.95,
        _GreetingMood.night => 0.86,
      };

  @override
  void initState() {
    super.initState();
    final hour = DateTime.now().hour;
    _mood = (hour >= 5 && hour <= 10)
        ? _GreetingMood.morning
        : (hour >= 11 && hour <= 17)
            ? _GreetingMood.daytime
            : _GreetingMood.night;
    _idleEvent = _random.nextInt(4);

    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _surpriseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..addListener(_onSurpriseTick);
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..addListener(_onAmbientExpressionTick);
    _afterglowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..addListener(_onAfterglowTick);
    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    )
      ..addListener(_onHopTick)
      ..addStatusListener(_onHopStatus);
    _bubbleScale = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(
        parent: _bubbleController,
        curve: Curves.elasticOut,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _bubbleOpacity = CurvedAnimation(
      parent: _bubbleController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );

    if (widget.routeAnimation.status == AnimationStatus.completed) {
      _onRouteEntered();
    } else {
      widget.routeAnimation.addStatusListener(_handleRouteStatus);
    }
  }

  void _pickNextIdleEvent() {
    var next = _random.nextInt(4);
    if (next == _idleEvent) {
      next = (next + 1 + _random.nextInt(3)) % 4;
    }
    _idleEvent = next;
  }

  double _bell(double value, double start, double end) {
    if (value <= start || value >= end) return 0.0;
    final norm = (value - start) / (end - start);
    return math.sin(norm * math.pi);
  }

  void _onAmbientExpressionTick() {
    if (!mounted ||
        _isClosing ||
        _isPetting ||
        _surpriseController.isAnimating ||
        _afterglowController.isAnimating) {
      return;
    }
    final v = _ambientController.value;
    if (v < _lastAmbientValue) {
      _pickNextIdleEvent();
    }
    _lastAmbientValue = v;

    final t = v * math.pi * 2.0;
    var eyeClosure = _baseEyeClosure;
    var pupil = 0.88 + math.sin(t) * 0.06;
    var earAngle = -0.14;
    var earTwitchLeft = 0.0;
    var earTwitchRight = 0.0;
    var lookX = 0.0;
    var lookY = -0.05;
    var smile = _baseSmile;
    var blush = 0.80;
    var whisker = 0.20;
    var sniff = 0.0;

    switch (_idleEvent) {
      case 0:
        // Slow trusting blink (deeper at night).
        final blinkPeak = _mood == _GreetingMood.night ? 0.98 : 0.92;
        final blink = _bell(v, 0.25, 0.62);
        eyeClosure = (_baseEyeClosure + blink * (blinkPeak - _baseEyeClosure))
            .clamp(0.0, 1.0);
        smile = _baseSmile + blink * 0.08;
      case 1:
        // Alternating ear twitches.
        earTwitchLeft = _bell(v, 0.18, 0.36) * 0.18;
        earTwitchRight = _bell(v, 0.56, 0.74) * 0.18;
        earAngle = -0.18;
        pupil = 0.94;
      case 2:
        // Gentle glance left and right.
        lookX = math.sin(t) * 0.34;
        lookY = -0.08 + math.sin(t * 2.0) * 0.06;
        whisker = 0.24 + math.sin(t).abs() * 0.08;
      default:
        // Warm grin + subtle sniff for bear.
        final wave = _bell(v, 0.15, 0.85);
        smile = (_baseSmile + wave * 0.14).clamp(0.0, 1.0);
        blush = 0.80 + wave * 0.16;
        whisker = 0.22 + wave * 0.12;
        if (widget.character == MihuuMascotCharacter.bear) {
          sniff = wave * 0.8;
        }
    }

    setState(() {
      _petState = MihuuMascotPetState(
        eyeClosure: eyeClosure,
        pupilDilation: pupil,
        smileIntensity: smile,
        blushIntensity: blush,
        earAngle: earAngle,
        earTwitchLeft: earTwitchLeft,
        earTwitchRight: earTwitchRight,
        eyeLookOffset: Offset(lookX, lookY),
        whiskerForward: whisker,
        sniffPhase: sniff,
        furWave: 0.24,
      );
    });
  }

  void _onSurpriseTick() {
    if (!mounted || _isClosing || _isPetting) return;
    final p = _surpriseController.value;

    double eyeClosure;
    double pupil;
    double earAngle;
    double lookY;
    double blush;
    double smile;
    double tongue;
    double whisker;

    if (p < 0.22) {
      // Beat 1: Surprised awakening / realization.
      final e = Curves.easeOutCubic.transform(p / 0.22);
      final startEye = switch (_mood) {
        _GreetingMood.morning => 0.45,
        _GreetingMood.daytime => 0.0,
        _GreetingMood.night => 0.28,
      };
      eyeClosure = startEye + (_baseEyeClosure - startEye) * e;
      pupil = 0.55 + 0.45 * e;
      earAngle = -0.25 * e;
      lookY = 0.0;
      blush = 0.30 * e;
      smile = 0.25 * e;
      tongue = 0.0;
      whisker = 0.10 * e;
    } else if (p < 0.54) {
      // Beat 2: Quick gentle blink + glance up toward greeting bubble.
      final bp = (p - 0.22) / 0.32;
      final blink = _bell(bp, 0.20, 0.58);
      eyeClosure = (_baseEyeClosure + blink * (0.95 - _baseEyeClosure))
          .clamp(0.0, 1.0);
      pupil = 0.96;
      earAngle = -0.22 + 0.06 * bp;
      lookY = -0.35 * _bell(bp, 0.0, 1.0);
      blush = 0.30 + 0.35 * bp;
      smile = 0.25 + 0.45 * bp;
      tongue = 0.0;
      whisker = 0.10 + 0.15 * bp;
    } else {
      // Beat 3: Warm smile, blush swell, brief tongue peek then tuck in.
      final sp = Curves.easeOutCubic.transform((p - 0.54) / 0.46);
      eyeClosure = _baseEyeClosure;
      pupil = 0.96 - 0.08 * sp;
      earAngle = -0.16 + 0.02 * sp;
      lookY = -0.05 * sp;
      blush = 0.65 + 0.20 * sp;
      smile = 0.70 + (_baseSmile - 0.70) * sp;
      tongue = _bell((p - 0.54) / 0.46, 0.08, 0.72) * 0.36;
      whisker = 0.25 - 0.03 * sp;
    }

    setState(() {
      _petState = MihuuMascotPetState(
        eyeClosure: eyeClosure,
        pupilDilation: pupil,
        earAngle: earAngle,
        eyeLookOffset: Offset(0.0, lookY),
        blushIntensity: blush,
        smileIntensity: smile,
        tongueOut: tongue,
        whiskerForward: whisker,
        furWave: 0.26,
      );
    });
  }

  void _onAfterglowTick() {
    if (!mounted || _isClosing || _isPetting) return;
    final p = _afterglowController.value;
    final ease = Curves.easeOutCubic.transform(p);

    // Gradually open eyes from closed, add one soft slow blink, then settle.
    final openEye = p < 0.45
        ? 1.0 - Curves.easeOutCubic.transform(p / 0.45) * (1.0 - _baseEyeClosure)
        : _baseEyeClosure;
    final slowBlink = p >= 0.45 ? _bell(p, 0.45, 0.85) * 0.85 : 0.0;
    final eyeClosure = math.max(openEye, slowBlink).clamp(0.0, 1.0);

    setState(() {
      _petState = MihuuMascotPetState(
        eyeClosure: eyeClosure,
        pupilDilation: 0.88,
        blushIntensity: 0.95 - 0.15 * ease,
        smileIntensity: 0.88 + (_baseSmile - 0.88) * ease,
        kneadIntensity: 0.75 * (1.0 - ease),
        earAngle: -0.14 * ease,
        whiskerForward: 0.22 * ease,
        furWave: 0.50 - 0.26 * ease,
      );
    });
  }

  void _handleRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.routeAnimation.removeStatusListener(_handleRouteStatus);
      _onRouteEntered();
    }
  }

  void _onHopTick() {
    if (!mounted || _isClosing || _isPetting) return;
    final p = _hopController.value;
    // Trigger burst particles & landing dust right as the mascot lands (Opsi C).
    if (!_burstFired && p >= 0.76) {
      _burstFired = true;
      _burstController.forward(from: 0.0);
    }
    // Peak joyful ^ ^ expression while airborne, settling back on landing.
    if (p >= 0.14 && p < 0.78) {
      final airProgress = (p - 0.14) / (0.78 - 0.14);
      final joy = math.sin(airProgress * math.pi);
      setState(() {
        _petState = MihuuMascotPetState(
          eyeClosure: (joy * 1.1).clamp(0.0, 1.0),
          pupilDilation: 1.0,
          blushIntensity: 0.78 + 0.22 * joy,
          smileIntensity: 0.92 + 0.08 * joy,
          earAngle: -0.26 * joy,
          whiskerForward: 0.32 * joy,
          furWave: 0.34,
        );
      });
    }
  }

  void _onHopStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && !_isClosing) {
      _bubbleController.forward();
      _surpriseController.forward(from: 0.0);
    }
  }

  void _onRouteEntered() {
    if (!mounted || _isClosing) return;
    _ambientController.repeat();
    final reduceMotion = ref.read(userProfileProvider).reduceMotion;
    if (reduceMotion) {
      _burstFired = true;
      _bubbleController.forward();
      _burstController.forward(from: 0.0);
      _surpriseController.forward(from: 0.0);
    } else {
      _burstFired = false;
      // Wait one frame after route completion so Hero has fully landed before
      // transforming the mascot widget.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isClosing || _isPetting) return;
        _hopController.forward(from: 0.0);
      });
    }
  }

  void _close() {
    if (_isClosing || !mounted) return;
    setState(() {
      _isClosing = true;
      _isPetting = false;
      _petState = const MihuuMascotPetState();
    });
    _stopPurrHaptic();
    _hopController.stop();
    _surpriseController.stop();
    _burstController.stop();
    _ambientController.stop();
    _afterglowController.stop();
    _bubbleController.reverse();
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _onPetStart(Offset localPosition) {
    if (_isClosing) return;
    _afterglowController.stop();
    _hopController.stop();
    final dx = ((localPosition.dx - 90) / 90.0).clamp(-1.0, 1.0);
    final dy = ((localPosition.dy - 90) / 90.0).clamp(-1.0, 1.0);
    setState(() {
      _isPetting = true;
      _petState = MihuuMascotPetState(
        isPetting: true,
        petIntensity: 1.0,
        eyeClosure: 1.0,
        blushIntensity: 0.95,
        smileIntensity: 0.85,
        kneadIntensity: 0.75,
        pointerOffset: Offset(dx, dy),
        furWave: 0.5,
      );
    });
    _startPurrHaptic();
  }

  void _onPetUpdate(Offset localPosition) {
    if (!_isPetting || _isClosing) return;
    final dx = ((localPosition.dx - 90) / 90.0).clamp(-1.0, 1.0);
    final dy = ((localPosition.dy - 90) / 90.0).clamp(-1.0, 1.0);
    setState(() {
      _petState = MihuuMascotPetState(
        isPetting: true,
        petIntensity: 1.0,
        eyeClosure: 1.0,
        blushIntensity: 0.95,
        smileIntensity: 0.85,
        kneadIntensity: 0.75,
        pointerOffset: Offset(dx, dy),
        furWave: 0.5,
      );
    });
  }

  void _onPetEnd() {
    if (!_isPetting) return;
    _stopPurrHaptic();
    setState(() {
      _isPetting = false;
    });
    if (!_isClosing) {
      _afterglowController.forward(from: 0.0);
    } else {
      setState(() {
        _petState = const MihuuMascotPetState();
      });
    }
  }

  void _startPurrHaptic() {
    final reduceMotion = ref.read(userProfileProvider).reduceMotion;
    if (reduceMotion) return;
    HapticFeedback.selectionClick();
    _purrHapticTimer?.cancel();
    _purrHapticTimer = Timer.periodic(
      const Duration(milliseconds: 220),
      (_) {
        if (!mounted || !_isPetting) return;
        HapticFeedback.selectionClick();
      },
    );
  }

  void _stopPurrHaptic() {
    _purrHapticTimer?.cancel();
    _purrHapticTimer = null;
  }

  @override
  void dispose() {
    widget.routeAnimation.removeStatusListener(_handleRouteStatus);
    _stopPurrHaptic();
    _surpriseController
      ..removeListener(_onSurpriseTick)
      ..dispose();
    _burstController.dispose();
    _ambientController
      ..removeListener(_onAmbientExpressionTick)
      ..dispose();
    _afterglowController
      ..removeListener(_onAfterglowTick)
      ..dispose();
    _hopController
      ..removeListener(_onHopTick)
      ..removeStatusListener(_onHopStatus)
      ..dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    final displayText = _isPetting
        ? MascotGreetingMessages.petResponse(widget.character)
        : widget.greetingText;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                // Speech bubble popping out right above the mascot's head.
                Transform.translate(
                  offset: const Offset(0, 32),
                  child: FadeTransition(
                    opacity: _bubbleOpacity,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.35),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _bubbleController,
                          curve: Curves.easeOutBack,
                          reverseCurve: Curves.easeInCubic,
                        ),
                      ),
                      child: ScaleTransition(
                        scale: _bubbleScale,
                        alignment: const Alignment(-0.35, 1.0),
                        child: GestureDetector(
                          onTap: () {},
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ds.cardBackground,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.22),
                                      width: 1.4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.14),
                                        blurRadius: 18,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    child: Text(
                                      displayText,
                                      key: ValueKey<String>(displayText),
                                      textAlign: TextAlign.center,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        height: 1.38,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: const Alignment(-0.35, 0.0),
                                  child: CustomPaint(
                                    size: const Size(24, 13),
                                    painter: _BubbleTailPainter(
                                      fillColor: ds.cardBackground,
                                      borderColor: theme.colorScheme.primary
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Main mascot reusing the existing Hero tag 'maskot'.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  onPanDown: (details) => _onPetStart(details.localPosition),
                  onPanUpdate: (details) => _onPetUpdate(details.localPosition),
                  onPanEnd: (_) => _onPetEnd(),
                  onPanCancel: _onPetEnd,
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _burstController,
                        _ambientController,
                        _hopController,
                      ]),
                      builder: (context, child) {
                        final ambient = _ambientController.value;
                        final burst = _burstController.value;
                        final hp = _hopController.value;

                        double translateY = 0.0;
                        double scaleX = 1.0;
                        double scaleY = 1.0;
                        double angle = 0.0;
                        double camY = 0.0;
                        double camScale = 1.0;

                        if (hp > 0.0 && hp < 1.0) {
                          if (hp < 0.14) {
                            // Cute anticipation crouch.
                            final e = Curves.easeOutCubic.transform(hp / 0.14);
                            translateY = 14.0 * e;
                            scaleX = 1.0 + 0.12 * e;
                            scaleY = 1.0 - 0.12 * e;
                            camScale = 1.0 + 0.02 * e;
                          } else if (hp < 0.36) {
                            // Fast joyful launch upward with stretch (narrow & tall).
                            final t = Curves.easeOutCubic
                                .transform((hp - 0.14) / 0.22);
                            final stretch = math.sin(t * math.pi);
                            translateY = 14.0 - 214.0 * t;
                            scaleX = 1.0 - 0.16 * stretch + 0.08 * t;
                            scaleY = 1.0 + 0.18 * stretch + 0.08 * t;
                            angle = t * math.pi * 0.85;
                            camY = 44.0 * t;
                            camScale = 1.02 - 0.08 * t;
                          } else if (hp < 0.58) {
                            // Weightless floaty hang-time at peak: normal round shape.
                            final t = (hp - 0.36) / 0.22;
                            final floatBob = math.sin(t * math.pi) * 14.0;
                            translateY = -200.0 - floatBob;
                            scaleX = 1.08;
                            scaleY = 1.08;
                            angle = math.pi * (0.85 + 0.35 * t);
                            camY = 44.0 + math.sin(t * math.pi) * 8.0;
                            camScale = 0.94;
                          } else if (hp < 0.76) {
                            // Smooth gliding drop with downward stretch, returning to normal at impact.
                            final t = Curves.easeInCubic
                                .transform((hp - 0.58) / 0.18);
                            final stretch = math.sin(t * math.pi);
                            translateY = -200.0 + 200.0 * t;
                            scaleX = 1.08 - 0.08 * t - 0.14 * stretch;
                            scaleY = 1.08 - 0.08 * t + 0.16 * stretch;
                            angle = math.pi * (1.20 + 0.80 * t);
                            camY = 44.0 * (1.0 - t);
                            camScale = 0.94 + 0.06 * t;
                          } else if (hp < 0.90) {
                            // Soft wide landing squash + playful camera bump.
                            final t = (hp - 0.76) / 0.14;
                            final squash = math.sin(t * math.pi);
                            translateY = 6.0 * squash;
                            scaleX = 1.0 + 0.18 * squash;
                            scaleY = 1.0 - 0.16 * squash;
                            camY = -6.0 * math.sin(t * math.pi * 2.0) * (1.0 - t);
                            camScale = 1.0 + 0.025 * squash;
                          }
                        }

                        final airborneFactor =
                            (-translateY / 200.0).clamp(0.0, 1.0);
                        final shadowScale = 1.0 - 0.50 * airborneFactor;
                        final shadowAlpha = (0.20 - 0.12 * airborneFactor)
                            .clamp(0.04, 0.22);

                        return Transform.translate(
                          offset: Offset(0, camY),
                          child: Transform.scale(
                            scale: camScale,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                // Full soft ambient radial glow + subtle sparkles (no sun rays).
                                Positioned(
                                  width: 480,
                                  height: 480,
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _SurpriseLightingPainter(
                                        ambientPhase: ambient,
                                        burstProgress: burst,
                                        glowColor: ds.decorationPrimary,
                                        accentColor: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                // Soft ground shadow reacting to jump height.
                                Positioned(
                                  bottom: 12,
                                  child: IgnorePointer(
                                    child: Transform.scale(
                                      scaleX: shadowScale,
                                      scaleY: shadowScale,
                                      child: Container(
                                        width: 112,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          color: Colors.black
                                              .withValues(alpha: shadowAlpha),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Landing dust puffs synced to burstController.
                                Positioned(
                                  bottom: 0,
                                  width: 280,
                                  height: 90,
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _LandingDustPainter(
                                        progress: burst,
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(0, translateY),
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0018)
                                      ..rotateY(angle),
                                    child: Transform(
                                      alignment: Alignment.bottomCenter,
                                      transform: Matrix4.diagonal3Values(
                                        scaleX,
                                        scaleY,
                                        1.0,
                                      ),
                                      child: child,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Center(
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
                            character: widget.character,
                            animation: animation,
                            flightDirection: flightDirection,
                          ),
                          child: MihuuAnimatedMascot(
                            character: widget.character,
                            pose: MihuuMascotPose.peeking,
                            size: 168,
                            animate: false,
                            interactive: false,
                            petState: _petState,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  const _BubbleTailPainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(w * 0.20, h * 0.72, w * 0.74, h)
      ..quadraticBezierTo(w * 0.56, h * 0.50, w, 0)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    final borderPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(w * 0.20, h * 0.72, w * 0.74, h)
      ..quadraticBezierTo(w * 0.56, h * 0.50, w, 0);

    canvas.drawPath(
      borderPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}

class _SurpriseLightingPainter extends CustomPainter {
  const _SurpriseLightingPainter({
    required this.ambientPhase,
    required this.burstProgress,
    required this.glowColor,
    required this.accentColor,
  });

  final double ambientPhase;
  final double burstProgress;
  final Color glowColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final maxR = size.width * 0.5;
    final easedBurst = Curves.easeOutCubic.transform(burstProgress);
    final pulse = 0.5 + 0.5 * math.sin(ambientPhase * math.pi * 2.0 * 2.0);

    // 1. Full soft radial ambient glow fading seamlessly to transparent.
    final glowRadius = maxR * (0.88 + 0.08 * easedBurst + 0.04 * pulse);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.30 + 0.06 * pulse),
          glowColor.withValues(alpha: 0.24 + 0.05 * pulse),
          glowColor.withValues(alpha: 0.08),
          glowColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.38, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, glowPaint);

    // 2. One-time surprise pop burst particles.
    if (burstProgress > 0.0 && burstProgress < 1.0) {
      final fade = (1.0 - burstProgress).clamp(0.0, 1.0);
      const count = 12;
      for (var i = 0; i < count; i++) {
        final angle = (i * math.pi * 2.0) / count + 0.22;
        final dist = 54.0 + (82.0 + (i % 3) * 18.0) * easedBurst;
        final pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
        final color = i.isEven ? accentColor : glowColor;
        if (i % 3 == 0) {
          _drawSparkle(canvas, pos, 6.5 * (0.6 + 0.4 * fade),
              Colors.white.withValues(alpha: 0.85 * fade));
        } else {
          canvas.drawCircle(
            pos,
            3.2 * (0.6 + 0.4 * fade),
            Paint()..color = color.withValues(alpha: 0.8 * fade),
          );
        }
      }
    }

    // 4. Persistent ambient twinkling sparkles beside the mascot (inside screen bounds).
    const stars = [
      (Offset(0.26, 0.44), 7.2, 0.0),
      (Offset(0.74, 0.42), 6.5, 0.32),
      (Offset(0.29, 0.64), 5.0, 0.65),
      (Offset(0.71, 0.62), 5.6, 0.18),
    ];
    for (final (norm, baseR, offset) in stars) {
      final pos = Offset(size.width * norm.dx, size.height * norm.dy);
      final twinkle =
          0.5 + 0.5 * math.sin((ambientPhase + offset) * math.pi * 2.0 * 2.0);
      final r = baseR * (0.55 + 0.45 * twinkle);
      final alpha = (0.35 + 0.55 * twinkle) * easedBurst;
      _drawSparkle(
        canvas,
        pos,
        r,
        Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Color color) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SurpriseLightingPainter oldDelegate) {
    return oldDelegate.ambientPhase != ambientPhase ||
        oldDelegate.burstProgress != burstProgress ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.accentColor != accentColor;
  }
}

class _LandingDustPainter extends CustomPainter {
  const _LandingDustPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final baseY = size.height - 20.0;
    final centerX = size.width / 2.0;

    // Symmetrical left & right soft dust puffs expanding outward.
    const puffs = [
      (-1.0, 26.0, 76.0, 13.0, 22.0, -14.0),
      (1.0, 26.0, 76.0, 13.0, 22.0, -14.0),
      (-1.0, 14.0, 52.0, 10.0, 17.0, -24.0),
      (1.0, 14.0, 52.0, 10.0, 17.0, -24.0),
      (-1.0, 40.0, 96.0, 8.0, 14.0, -8.0),
      (1.0, 40.0, 96.0, 8.0, 14.0, -8.0),
    ];

    for (final (dir, startDx, endDx, startR, endR, liftY) in puffs) {
      final dx = centerX + dir * (startDx + (endDx - startDx) * eased);
      final dy = baseY + liftY * eased;
      final r = startR + (endR - startR) * eased;
      final alpha = 0.42 * fade * fade;
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LandingDustPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
