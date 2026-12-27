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

class _MascotGreetingRoutePageState
    extends ConsumerState<_MascotGreetingRoutePage>
    with TickerProviderStateMixin {
  static const MihuuMascotPetState _greetingExpression = MihuuMascotPetState(
    eyeClosure: 0.0,
    pupilDilation: 1.0,
    smileIntensity: 1.0,
    blushIntensity: 0.95,
    tongueOut: 0.40,
    earAngle: -0.20,
    whiskerForward: 0.30,
    furWave: 0.30,
  );

  late final AnimationController _bubbleController;
  late final AnimationController _surpriseController;
  late final AnimationController _burstController;
  late final AnimationController _ambientController;
  late final Animation<double> _bubbleScale;
  late final Animation<double> _bubbleOpacity;

  Timer? _purrHapticTimer;
  bool _isPetting = false;
  bool _isClosing = false;
  MihuuMascotPetState _petState = const MihuuMascotPetState();

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _surpriseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..addListener(_onSurpriseTick);
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..addListener(_onAmbientExpressionTick);
    _bubbleScale = CurvedAnimation(
      parent: _bubbleController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    _bubbleOpacity = CurvedAnimation(
      parent: _bubbleController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );

    if (widget.routeAnimation.status == AnimationStatus.completed) {
      _onRouteEntered();
    } else {
      widget.routeAnimation.addStatusListener(_handleRouteStatus);
    }
  }

  void _onAmbientExpressionTick() {
    if (!mounted ||
        _isClosing ||
        _isPetting ||
        _surpriseController.isAnimating) {
      return;
    }
    final t = _ambientController.value * math.pi * 2.0;
    final lookX = math.sin(t) * 0.28;
    final lookY = -0.10 + math.sin(t * 2.0) * 0.12;
    final twitchPulse = math.max(0.0, math.sin(t * 2.0 - 1.2));
    final earTwitch = twitchPulse * twitchPulse * 0.11;
    setState(() {
      _petState = MihuuMascotPetState(
        eyeClosure: 0.0,
        pupilDilation: 0.92 + math.sin(t * 2.0) * 0.08,
        smileIntensity: 0.94 + math.sin(t) * 0.06,
        blushIntensity: 0.92 + math.sin(t * 2.0) * 0.08,
        tongueOut: 0.38,
        earAngle: -0.20,
        earTwitchRight: earTwitch,
        eyeLookOffset: Offset(lookX, lookY),
        whiskerForward: 0.28 + math.sin(t * 2.0) * 0.06,
        furWave: 0.28,
      );
    });
  }

  void _onSurpriseTick() {
    if (!mounted || _isClosing || _isPetting) return;
    final p = _surpriseController.value;
    final ease = Curves.easeOutCubic.transform(p);
    // Smoothly open into a delighted wide-eyed surprised smile.
    setState(() {
      _petState = MihuuMascotPetState(
        eyeClosure: 0.0,
        pupilDilation: 0.90 * ease,
        earAngle: -0.16 * ease,
        blushIntensity: 0.85 * ease,
        smileIntensity: 0.85 * ease,
        tongueOut: 0.35 * ease,
        whiskerForward: 0.2 * ease,
        furWave: 0.25 * ease,
      );
    });
  }

  void _handleRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.routeAnimation.removeStatusListener(_handleRouteStatus);
      _onRouteEntered();
    }
  }

  void _onRouteEntered() {
    if (!mounted || _isClosing) return;
    _bubbleController.forward();
    _surpriseController.forward(from: 0.0);
    _burstController.forward(from: 0.0);
    _ambientController.repeat();
  }

  void _close() {
    if (_isClosing || !mounted) return;
    setState(() {
      _isClosing = true;
      _isPetting = false;
      _petState = const MihuuMascotPetState();
    });
    _stopPurrHaptic();
    _surpriseController.stop();
    _burstController.stop();
    _ambientController.stop();
    _bubbleController.reverse();
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _onPetStart(Offset localPosition) {
    if (_isClosing) return;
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
      _petState =
          _isClosing ? const MihuuMascotPetState() : _greetingExpression;
    });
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
                // Speech bubble with soft pop animation.
                FadeTransition(
                  opacity: _bubbleOpacity,
                  child: ScaleTransition(
                    scale: _bubbleScale,
                    alignment: Alignment.bottomCenter,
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
                                    color: Colors.black.withValues(alpha: 0.14),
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
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    height: 1.38,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            CustomPaint(
                              size: const Size(18, 9),
                              painter: _BubbleTailPainter(
                                fillColor: ds.cardBackground,
                                borderColor: theme.colorScheme.primary
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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
                      ]),
                      builder: (context, child) {
                        final ambient = _ambientController.value;
                        final burst = _burstController.value;

                        return Stack(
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
                            child!,
                          ],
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
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    final borderPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height)
      ..lineTo(size.width, 0);

    canvas.drawPath(
      borderPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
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

    // 4. Persistent ambient twinkling sparkles around the mascot.
    const stars = [
      (Offset(0.18, 0.28), 7.0, 0.0),
      (Offset(0.84, 0.26), 6.2, 0.32),
      (Offset(0.14, 0.64), 4.8, 0.65),
      (Offset(0.86, 0.60), 5.4, 0.18),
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
