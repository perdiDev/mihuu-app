import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';

/// Global flag tracking whether the interactive mascot modal is open.
/// While true, the header origin icon and bottom navbar perched mascot hide
/// so only a single mascot is visible at a time.
final ValueNotifier<bool> mihuuMascotModalOpen = ValueNotifier<bool>(false);

/// Real-time petting and reaction state passed from the interactive mascot modal.
/// Every parameter is continuous so eye shape, ear angle, and fur height
/// interpolate smoothly without abrupt frame swaps.
@immutable
class MihuuMascotPetState {
  const MihuuMascotPetState({
    this.isPetting = false,
    this.petIntensity = 0.0,
    this.eyeClosure = 0.0,
    this.earAngle = 0.0,
    this.earTwitchLeft = 0.0,
    this.earTwitchRight = 0.0,
    this.furHeight = 0.0,
    this.pointerOffset = Offset.zero,
    this.eyeLookOffset = Offset.zero,
    this.isChinScratch = false,
    this.furWave = 0.0,
    this.kneadPhase = 0.0,
    this.kneadIntensity = 0.0,
    this.postPetBlink = 0.0,
    this.headShake = 0.0,
    this.sniffPhase = 0.0,
    this.tongueOut = 0.0,
    this.pupilDilation = 0.0,
    this.blushIntensity = 0.0,
    this.whiskerForward = 0.0,
    this.smileIntensity = 0.0,
  });

  final bool isPetting;

  /// 0 = neutral, 1 = deeply enjoying pets.
  final double petIntensity;

  /// Continuous eye shape: 0.0 = wide open, 0.5 = half-closed eyelid, 1.0 = curved `^ ^`.
  final double eyeClosure;

  /// Continuous ear angle offset in radians (negative = perked up, positive = relaxed).
  final double earAngle;

  /// Independent left ear twitch in radians.
  final double earTwitchLeft;

  /// Independent right ear twitch in radians.
  final double earTwitchRight;

  /// Continuous fur height multiplier (0.0 = flat, 1.0 = softly fluffed).
  final double furHeight;

  /// Normalized finger offset relative to mascot center (`-1..1` per axis).
  final Offset pointerOffset;

  /// Normalized pupil gaze offset (`-1..1` per axis) following the finger.
  final Offset eyeLookOffset;

  /// True when the user scratches near the lower chin area.
  final bool isChinScratch;

  /// 0..1 wave progress traveling from head to tail for pleased fur fluff.
  final double furWave;

  /// Continuous phase driving alternating front paw kneading.
  final double kneadPhase;

  /// 0..1 kneading amplitude (ramps up in deep purr stage).
  final double kneadIntensity;

  /// 0..1 slow blink executed after the finger lifts.
  final double postPetBlink;

  /// -1..1 decaying horizontal head shake during settle.
  final double headShake;

  /// Continuous phase for bear nose sniff.
  final double sniffPhase;

  /// 0..1 tongue stick-out for the honey bear while petted.
  final double tongueOut;

  /// 0..1 extra pupil dilation when touched.
  final double pupilDilation;

  /// 0..1 rosy cheek blush intensity.
  final double blushIntensity;

  /// 0..1 whisker push-forward intensity.
  final double whiskerForward;

  /// 0..1 mouth smile curve intensity.
  final double smileIntensity;
}

/// Controls how [MihuuAnimatedMascot] sits relative to its host widget.
enum MihuuMascotPose {
  /// Peeks playfully over the top border of a card with tiny resting paws.
  peeking,

  /// Perches on top of the floating navbar dock with paws gripping the rim.
  perched,

  /// Compact face badge used inside Theme Studio preview cards.
  miniBadge,
}

/// Cute offline custom-painted animated character for themed Mihuu surfaces.
/// Each themed cat preset has its own silhouette, accessory, palette, and
/// idle/tap animation personality.
class MihuuAnimatedMascot extends StatefulWidget {
  const MihuuAnimatedMascot({
    super.key,
    required this.character,
    this.pose = MihuuMascotPose.peeking,
    this.size = 46,
    this.animate = true,
    this.interactive = true,
    this.flipHorizontal = false,
    this.petState,
    this.showIdleTail = false,
    this.walkPhase = 0.0,
    this.walkIntensity = 0.0,
    this.walkDirection = 1.0,
  });

  final MihuuMascotCharacter character;
  final MihuuMascotPose pose;
  final double size;
  final bool animate;
  final bool interactive;
  final bool flipHorizontal;
  final MihuuMascotPetState? petState;
  final bool showIdleTail;

  /// Continuous phase driving alternating 2-paw walk cycle.
  final double walkPhase;

  /// 0 = standing still (both paws planted), 1 = actively walking.
  final double walkIntensity;

  /// Horizontal movement direction: 1.0 = right, -1.0 = left.
  final double walkDirection;

  @override
  State<MihuuAnimatedMascot> createState() => _MihuuAnimatedMascotState();
}

class _MihuuAnimatedMascotState extends State<MihuuAnimatedMascot>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _tapController;
  bool _idleRunning = false;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: _idleDurationFor(widget.character),
    );
    _tapController = AnimationController(
      vsync: this,
      duration: _tapDurationFor(widget.character),
    );
  }

  static Duration _idleDurationFor(MihuuMascotCharacter character) {
    return switch (character) {
      MihuuMascotCharacter.pastelCat => const Duration(milliseconds: 4600),
      MihuuMascotCharacter.moonCat => const Duration(milliseconds: 5400),
      MihuuMascotCharacter.strawberryCat => const Duration(milliseconds: 2800),
      MihuuMascotCharacter.bear => const Duration(milliseconds: 4000),
      MihuuMascotCharacter.none => const Duration(milliseconds: 4200),
    };
  }

  static Duration _tapDurationFor(MihuuMascotCharacter character) {
    return switch (character) {
      MihuuMascotCharacter.pastelCat => const Duration(milliseconds: 850),
      MihuuMascotCharacter.moonCat => const Duration(milliseconds: 1050),
      MihuuMascotCharacter.strawberryCat => const Duration(milliseconds: 780),
      MihuuMascotCharacter.bear => const Duration(milliseconds: 850),
      MihuuMascotCharacter.none => const Duration(milliseconds: 850),
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIdleLoop();
  }

  @override
  void didUpdateWidget(covariant MihuuAnimatedMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final characterChanged = oldWidget.character != widget.character;
    if (characterChanged) {
      _idleController.duration = _idleDurationFor(widget.character);
      _tapController.duration = _tapDurationFor(widget.character);
      _tapController.value = 0.0;
    }
    if (oldWidget.animate != widget.animate ||
        characterChanged ||
        oldWidget.pose != widget.pose) {
      _syncIdleLoop(restart: characterChanged);
    }
  }

  void _syncIdleLoop({bool restart = false}) {
    final disableMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shouldAnimate = widget.animate &&
        !disableMotion &&
        widget.character != MihuuMascotCharacter.none &&
        widget.pose != MihuuMascotPose.miniBadge;

    if (shouldAnimate && (!_idleRunning || restart)) {
      _idleRunning = true;
      _idleController.repeat();
    } else if (!shouldAnimate && _idleRunning) {
      _idleRunning = false;
      _idleController
        ..stop()
        ..value = 0.0;
    }
  }

  void _handleTap() {
    if (!widget.interactive || widget.character == MihuuMascotCharacter.none) {
      return;
    }
    HapticFeedback.selectionClick();
    _tapController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _idleController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  String get _semanticLabel {
    return switch (widget.character) {
      MihuuMascotCharacter.pastelCat => 'Karakter kucing pastel lucu',
      MihuuMascotCharacter.moonCat => 'Karakter kucing malam lucu',
      MihuuMascotCharacter.strawberryCat => 'Karakter kucing stroberi lucu',
      MihuuMascotCharacter.bear => 'Karakter beruang madu lucu',
      MihuuMascotCharacter.none => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (widget.character == MihuuMascotCharacter.none) {
      return const SizedBox.shrink();
    }

    final ds = MihuuDesignSystem.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _MascotPalette.resolve(
      character: widget.character,
      ds: ds,
      isDark: isDark,
    );

    final aspect = switch (widget.pose) {
      MihuuMascotPose.peeking => const Size(1.34, 0.90),
      MihuuMascotPose.perched => const Size(1.38, 1.00),
      MihuuMascotPose.miniBadge => const Size(1.18, 1.02),
    };

    final width = widget.size * aspect.width;
    final height = widget.size * aspect.height;

    final painted = RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_idleController, _tapController]),
        builder: (context, _) {
          final child = CustomPaint(
            size: Size(width, height),
            painter: _MihuuMascotPainter(
              character: widget.character,
              pose: widget.pose,
              palette: palette,
              idleProgress: _idleController.value,
              tapProgress: _tapController.value,
              petState: widget.petState,
              showIdleTail: widget.showIdleTail,
              walkPhase: widget.walkPhase,
              walkIntensity: widget.walkIntensity,
              walkDirection: widget.walkDirection,
            ),
          );
          if (!widget.flipHorizontal) return child;
          return Transform.flip(flipX: true, child: child);
        },
      ),
    );

    if (!widget.interactive) {
      return IgnorePointer(child: painted);
    }

    return Semantics(
      label: _semanticLabel,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _handleTap,
        child: painted,
      ),
    );
  }
}

@immutable
class _MascotPalette {
  const _MascotPalette({
    required this.furMain,
    required this.furShade,
    required this.earInner,
    required this.muzzle,
    required this.outline,
    required this.eyeColor,
    required this.eyeGlow,
    required this.blush,
    required this.nose,
    required this.pawPad,
    required this.accent,
    required this.accentSecondary,
    required this.sparkle,
  });

  final Color furMain;
  final Color furShade;
  final Color earInner;
  final Color muzzle;
  final Color outline;
  final Color eyeColor;
  final Color? eyeGlow;
  final Color blush;
  final Color nose;
  final Color pawPad;
  final Color accent;
  final Color accentSecondary;
  final Color sparkle;

  static _MascotPalette resolve({
    required MihuuMascotCharacter character,
    required MihuuDesignSystem ds,
    required bool isDark,
  }) {
    switch (character) {
      case MihuuMascotCharacter.pastelCat:
        // Warm cream calico cat with soft peach patch & dusty rose ribbon.
        return _MascotPalette(
          furMain: isDark ? const Color(0xFFF6EDE6) : const Color(0xFFFFFCF7),
          furShade: isDark ? const Color(0xFFE3C4AE) : const Color(0xFFF4D0B5),
          earInner: const Color(0xFFFFC1CF),
          muzzle: const Color(0xFFFFFFFF),
          outline: const Color(0xFF5D403D),
          eyeColor: const Color(0xFF3E2623),
          eyeGlow: null,
          blush: const Color(0xFFFFA8BB),
          nose: const Color(0xFFE68399),
          pawPad: const Color(0xFFFFC2D0),
          accent: const Color(0xFFE4849B),
          accentSecondary: const Color(0xFFE9BA96),
          sparkle: const Color(0xFFFF9DB5),
        );
      case MihuuMascotCharacter.moonCat:
        // Velvet indigo night cat with golden moon mark & glowing eyes.
        return _MascotPalette(
          furMain: isDark ? const Color(0xFF3E4570) : const Color(0xFF4F598B),
          furShade: isDark ? const Color(0xFF2D3256) : const Color(0xFF3B436F),
          earInner: const Color(0xFFECC974),
          muzzle: const Color(0xFF565F8F),
          outline: isDark ? const Color(0xFF1D2038) : const Color(0xFF292F52),
          eyeColor: const Color(0xFFF5CE6A),
          eyeGlow: const Color(0xFFFFF2B8),
          blush: const Color(0xFF9F8CE8),
          nose: const Color(0xFFF0C66B),
          pawPad: const Color(0xFF9B8CE0),
          accent: const Color(0xFFEEC968),
          accentSecondary: const Color(0xFFFFF0B8),
          sparkle: const Color(0xFFFFDC73),
        );
      case MihuuMascotCharacter.strawberryCat:
        // Super-fluffy strawberry-milk kitten with rosy pink tips & berry clip.
        return _MascotPalette(
          furMain: isDark ? const Color(0xFFFFF2F5) : const Color(0xFFFFF8FA),
          furShade: const Color(0xFFFFCEDC),
          earInner: const Color(0xFFFFA9C2),
          muzzle: const Color(0xFFFFFFFF),
          outline: const Color(0xFF6B3948),
          eyeColor: const Color(0xFF421F2A),
          eyeGlow: null,
          blush: const Color(0xFFFF88AA),
          nose: const Color(0xFFEF6489),
          pawPad: const Color(0xFFFFB2C8),
          accent: const Color(0xFFFF5E84),
          accentSecondary: const Color(0xFF58B87D),
          sparkle: const Color(0xFFFF7AA2),
        );
      case MihuuMascotCharacter.bear:
        // Warm honey-caramel bear with cream snout.
        return _MascotPalette(
          furMain: isDark ? const Color(0xFFD9A372) : const Color(0xFFD0915D),
          furShade: isDark ? const Color(0xFFB9804F) : const Color(0xFFB67644),
          earInner: const Color(0xFFF9E4C8),
          muzzle: isDark ? const Color(0xFFFBECD8) : const Color(0xFFFFF2DF),
          outline: isDark ? const Color(0xFF3B2415) : const Color(0xFF52321D),
          eyeColor: isDark ? const Color(0xFF2B190E) : const Color(0xFF382012),
          eyeGlow: null,
          blush: const Color(0xFFF5A396),
          nose: const Color(0xFF4B2B18),
          pawPad: const Color(0xFFF8DDBE),
          accent: const Color(0xFFF5B841),
          accentSecondary: const Color(0xFFFCE4A6),
          sparkle: const Color(0xFFF5B841),
        );
      case MihuuMascotCharacter.none:
        return _MascotPalette(
          furMain: ds.cardBackground,
          furShade: ds.cardBorder,
          earInner: ds.decorationPrimary,
          muzzle: ds.cardBackground,
          outline: ds.cardBorder,
          eyeColor: ds.cardBorder,
          eyeGlow: null,
          blush: ds.decorationPrimary,
          nose: ds.decorationAccent,
          pawPad: ds.decorationPrimary,
          accent: ds.decorationAccent,
          accentSecondary: ds.decorationPrimary,
          sparkle: ds.decorationAccent,
        );
    }
  }
}

class _MihuuMascotPainter extends CustomPainter {
  const _MihuuMascotPainter({
    required this.character,
    required this.pose,
    required this.palette,
    required this.idleProgress,
    required this.tapProgress,
    this.petState,
    this.showIdleTail = false,
    this.walkPhase = 0.0,
    this.walkIntensity = 0.0,
    this.walkDirection = 1.0,
  });

  final MihuuMascotCharacter character;
  final MihuuMascotPose pose;
  final _MascotPalette palette;
  final double idleProgress;
  final double tapProgress;
  final MihuuMascotPetState? petState;
  final bool showIdleTail;
  final double walkPhase;
  final double walkIntensity;
  final double walkDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final isMini = pose == MihuuMascotPose.miniBadge;
    final isPerched = pose == MihuuMascotPose.perched;
    final phase = idleProgress * math.pi * 2;

    // Character-specific idle animation physics.
    final double bobY;
    final double tilt;
    final double earWiggle;
    final double tailSway;
    double blink = 0.0;

    switch (character) {
      case MihuuMascotCharacter.pastelCat:
        // Calm, cozy breathing sway.
        bobY = isMini ? 0.0 : math.sin(phase) * (h * 0.030);
        tilt = isMini ? 0.0 : math.sin(phase) * 0.036;
        earWiggle = isMini ? 0.0 : math.sin(phase * 2.0) * 0.045;
        tailSway = math.sin(phase) * 0.20;
        if (!isMini && idleProgress > 0.72 && idleProgress < 0.80) {
          blink = math.sin(((idleProgress - 0.72) / 0.08) * math.pi);
        }
      case MihuuMascotCharacter.moonCat:
        // Dreamy floating moonbeam drift with slow sleepy blinks.
        bobY = isMini ? 0.0 : math.sin(phase) * (h * 0.052) - h * 0.015;
        tilt = isMini ? 0.0 : math.sin(phase * 0.5 + 0.6) * 0.024;
        earWiggle = isMini ? 0.0 : math.sin(phase) * 0.025;
        tailSway = math.sin(phase) * 0.28;
        if (!isMini && idleProgress > 0.58 && idleProgress < 0.74) {
          blink = math.sin(((idleProgress - 0.58) / 0.16) * math.pi);
        }
      case MihuuMascotCharacter.strawberryCat:
        // Energetic, cheerful bouncy double-hop & rapid ear wiggle!
        bobY = isMini ? 0.0 : -math.sin(phase * 2.0).abs() * (h * 0.055);
        tilt = isMini ? 0.0 : math.sin(phase * 2.0) * 0.068;
        earWiggle = isMini ? 0.0 : math.sin(phase * 4.0) * 0.095;
        tailSway = math.sin(phase * 4.0) * 0.42;
        if (!isMini &&
            ((idleProgress > 0.30 && idleProgress < 0.39) ||
                (idleProgress > 0.78 && idleProgress < 0.87))) {
          final start = idleProgress < 0.5 ? 0.30 : 0.78;
          blink = math.sin(((idleProgress - start) / 0.09) * math.pi);
        }
      case MihuuMascotCharacter.bear:
      case MihuuMascotCharacter.none:
        // Warm gentle steady bob.
        bobY = isMini ? 0.0 : math.sin(phase) * (h * 0.032);
        tilt = isMini ? 0.0 : math.sin(phase * 0.5) * 0.028;
        earWiggle = isMini ? 0.0 : math.sin(phase * 2.0) * 0.05;
        tailSway = 0.0;
        if (!isMini && idleProgress > 0.68 && idleProgress < 0.77) {
          blink = math.sin(((idleProgress - 0.68) / 0.09) * math.pi);
        }
    }

    // Character-specific tap & petting reaction physics.
    final pet = petState;
    final petIntensity = pet?.petIntensity ?? 0.0;
    final isBear = character == MihuuMascotCharacter.bear;
    final isHappy = (tapProgress > 0.02 && tapProgress < 0.80) ||
        petIntensity > 0.55;
    final effectiveBlink = math
        .max(blink, pet?.postPetBlink ?? 0.0)
        .clamp(0.0, 1.0);
    final petDx = (pet?.pointerOffset.dx ?? 0.0).clamp(-1.0, 1.0);
    final petDy = (pet?.pointerOffset.dy ?? 0.0).clamp(-1.0, 1.0);
    final chinLift = (pet?.isChinScratch ?? false) ? -h * 0.045 * petIntensity : 0.0;
    final petLeanX = petDx * (isBear ? w * 0.055 : w * 0.036) * petIntensity;
    final petLeanY = petDy * (isBear ? h * 0.035 : h * 0.022) * petIntensity + chinLift;
    final petTilt = petDx * (isBear ? 0.095 : 0.075) * petIntensity;
    final waveFluff = pet != null && pet.furWave > 0.0 && pet.furWave < 1.0
        ? math.sin(pet.furWave * math.pi)
        : 0.0;
    final furHeight = (pet?.furHeight ?? waveFluff).clamp(0.0, 1.0);
    final furFluff = furHeight * (isBear ? 0.022 : 0.068);
    final headShakeOffset = (pet?.headShake ?? 0.0) * w * 0.045;
    final headShakeTilt = (pet?.headShake ?? 0.0) * 0.10;
    final bearSquint = isBear && petIntensity > 0.15 && petIntensity <= 0.65;
    final smoothEyeClosure = (pet?.eyeClosure ?? (isHappy ? 1.0 : effectiveBlink))
        .clamp(0.0, 1.0);
    final earAngleOffset = pet?.earAngle ?? 0.0;
    final earLeft = earWiggle + earAngleOffset + (pet?.earTwitchLeft ?? 0.0);
    final earRight = earWiggle + earAngleOffset + (pet?.earTwitchRight ?? 0.0);
    final blushAmt = pet?.blushIntensity ?? petIntensity;
    final whiskerAmt = pet?.whiskerForward ?? petIntensity;
    final smileAmt = pet?.smileIntensity ?? (isHappy ? 1.0 : 0.0);
    final kneadAmt = pet?.kneadIntensity ?? petIntensity;
    final eyeLook = pet?.eyeLookOffset ?? Offset.zero;

    var tapBounceY = 0.0;
    var scaleX = 1.0 + furFluff;
    var scaleY = 1.0 + furFluff * 0.55;
    var tapTilt = 0.0;
    if (tapProgress > 0 && tapProgress < 1) {
      switch (character) {
        case MihuuMascotCharacter.strawberryCat:
          // Super excited double-jump squash & stretch!
          final jump = math.sin(tapProgress * math.pi * 2).abs();
          tapBounceY = -jump * h * 0.16 * (1 - tapProgress * 0.35);
          final squish = math.sin(tapProgress * math.pi * 4) * (1 - tapProgress);
          scaleX *= 1.0 + squish * 0.13;
          scaleY *= 1.0 - squish * 0.11;
          tapTilt = math.sin(tapProgress * math.pi * 4) * 0.08 * (1 - tapProgress);
        case MihuuMascotCharacter.moonCat:
          // Cozy floaty purr-stretch upward.
          final floatUp = math.sin(tapProgress * math.pi);
          tapBounceY = -floatUp * h * 0.12;
          scaleX *= 1.0 - floatUp * 0.04;
          scaleY *= 1.0 + floatUp * 0.06;
        case MihuuMascotCharacter.pastelCat:
        case MihuuMascotCharacter.bear:
        case MihuuMascotCharacter.none:
          final jump = math.sin(tapProgress * math.pi);
          tapBounceY = -jump * h * 0.14;
          final squish = math.sin(tapProgress * math.pi * 3) * (1 - tapProgress);
          scaleX *= 1.0 + squish * 0.09;
          scaleY *= 1.0 - squish * 0.08;
      }
    }

    // Character-specific head silhouette proportions.
    final (headRx, headRy) = switch (character) {
      // Wide super chubby mochi kitten.
      MihuuMascotCharacter.strawberryCat => (
          isMini ? w * 0.40 : w * 0.365,
          isMini ? h * 0.35 : h * 0.325,
        ),
      // Sleeker slightly taller oval mystical night cat.
      MihuuMascotCharacter.moonCat => (
          isMini ? w * 0.34 : w * 0.305,
          isMini ? h * 0.37 : h * 0.345,
        ),
      // Balanced plump calico/bear silhouette.
      _ => (
          isMini ? w * 0.38 : w * 0.33,
          isMini ? h * 0.36 : h * 0.34,
        ),
    };

    final centerX = w * 0.5;
    final centerY = isMini
        ? h * 0.59
        : (isPerched ? h * 0.60 : h * 0.65);

    final strokeWidth = (w * 0.032).clamp(1.2, 2.3);
    final outlinePaint = Paint()
      ..color = palette.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()..color = palette.furMain;

    // Subtle head bob & tilt (max 4 deg) while walking.
    final clampedWalk = walkIntensity.clamp(0.0, 1.0);
    final walkBobY = -math.sin(walkPhase).abs() * h * 0.035 * clampedWalk;
    final walkTilt = math.sin(walkPhase) * (4.0 * math.pi / 180.0) * clampedWalk;
    if (clampedWalk > 0.0) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.65 + walkBobY);
      canvas.rotate(walkTilt);
      canvas.translate(-w * 0.5, -h * 0.65);
    }
    if (isPerched || showIdleTail) {
      final walkTailSway = math.sin(walkPhase) * (12.0 * math.pi / 180.0);
      final idleTailSway = math.sin(phase * 1.0) * (6.0 * math.pi / 180.0);
      final tipTwitch = (idleProgress > 0.72 && idleProgress < 0.80)
          ? math.sin(((idleProgress - 0.72) / 0.08) * math.pi) *
              (6.0 * math.pi / 180.0)
          : 0.0;
      final blendedTailSway = showIdleTail
          ? (idleTailSway * (1.0 - clampedWalk) +
              walkTailSway * clampedWalk +
              tipTwitch * (1.0 - clampedWalk))
          : tailSway;
      final tailBoost = (isHappy ? math.sin(tapProgress * 18) * 0.25 : 0.0) +
          (pet != null && pet.furWave > 0.0 && pet.furWave < 1.0
              ? math.sin(pet.furWave * math.pi * 2) * 0.22
              : 0.0);
      switch (character) {
        case MihuuMascotCharacter.pastelCat:
          _drawPastelCatTail(
            canvas,
            base: Offset(centerX + headRx * 0.85, centerY + headRy * 0.56),
            scale: w * 0.017,
            sway: blendedTailSway + tailBoost,
            strokeWidth: strokeWidth,
          );
        case MihuuMascotCharacter.moonCat:
          _drawMoonCatTail(
            canvas,
            base: Offset(centerX + headRx * 0.82, centerY + headRy * 0.52),
            scale: w * 0.017,
            sway: blendedTailSway + tailBoost * 0.6,
            strokeWidth: strokeWidth,
          );
        case MihuuMascotCharacter.strawberryCat:
          _drawStrawberryCatTail(
            canvas,
            base: Offset(centerX + headRx * 0.86, centerY + headRy * 0.60),
            scale: w * 0.016,
            sway: blendedTailSway + tailBoost * 1.4,
            strokeWidth: strokeWidth,
          );
        case MihuuMascotCharacter.bear:
        case MihuuMascotCharacter.none:
          break;
      }
    }

    // 2. Main head + ears + face transform group.
    canvas.save();
    canvas.translate(
      centerX + petLeanX + headShakeOffset,
      centerY + bobY + tapBounceY + petLeanY,
    );
    canvas.rotate(tilt + tapTilt + petTilt + headShakeTilt);
    canvas.scale(scaleX, scaleY);

    switch (character) {
      case MihuuMascotCharacter.pastelCat:
        _drawPastelCatEars(
          canvas,
          headRx: headRx,
          headRy: headRy,
          wiggleLeft: earLeft,
          wiggleRight: earRight,
          fillPaint: fillPaint,
          outlinePaint: outlinePaint,
        );
      case MihuuMascotCharacter.moonCat:
        _drawMoonCatEars(
          canvas,
          headRx: headRx,
          headRy: headRy,
          wiggleLeft: earLeft,
          wiggleRight: earRight,
          fillPaint: fillPaint,
          outlinePaint: outlinePaint,
        );
      case MihuuMascotCharacter.strawberryCat:
        _drawStrawberryCatEars(
          canvas,
          headRx: headRx,
          headRy: headRy,
          wiggleLeft: earLeft,
          wiggleRight: earRight,
          fillPaint: fillPaint,
          outlinePaint: outlinePaint,
        );
      case MihuuMascotCharacter.bear:
        _drawBearEars(
          canvas,
          headRx: headRx,
          headRy: headRy,
          wiggleLeft: earLeft,
          wiggleRight: earRight,
          fillPaint: fillPaint,
          outlinePaint: outlinePaint,
        );
      case MihuuMascotCharacter.none:
        break;
    }

    // Build head path (strawberryCat gets fluffy side cheek tufts!).
    final headPath = character == MihuuMascotCharacter.strawberryCat
        ? _buildFluffyKittenHeadPath(headRx, headRy)
        : (Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: headRx * 2,
              height: headRy * 2,
            ),
          ));
    canvas.drawPath(headPath, fillPaint);

    // Clipped interior markings & soft mochi shade.
    canvas.save();
    canvas.clipPath(headPath);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, headRy * 0.72),
        width: headRx * 1.9,
        height: headRy * 0.9,
      ),
      Paint()..color = palette.furShade.withValues(alpha: 0.42),
    );
    if (character == MihuuMascotCharacter.pastelCat) {
      // Asymmetrical warm calico patch on upper-right forehead!
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(headRx * 0.48, -headRy * 0.62),
          width: headRx * 0.95,
          height: headRy * 0.85,
        ),
        Paint()..color = palette.accentSecondary.withValues(alpha: 0.78),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-headRx * 0.58, -headRy * 0.76),
          width: headRx * 0.60,
          height: headRy * 0.54,
        ),
        Paint()..color = palette.furShade.withValues(alpha: 0.85),
      );
    } else if (character == MihuuMascotCharacter.strawberryCat) {
      // Soft pink kitten forehead crown tint.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -headRy * 0.88),
          width: headRx * 1.25,
          height: headRy * 0.52,
        ),
        Paint()..color = palette.furShade.withValues(alpha: 0.62),
      );
    }
    canvas.restore();

    // Crisp outline around head.
    canvas.drawPath(headPath, outlinePaint);

    // Character-specific forehead / ear accessories.
    if (character == MihuuMascotCharacter.pastelCat) {
      _drawPastelRibbonBow(
        canvas,
        center: Offset(-headRx * 0.52, -headRy * 0.76),
        size: headRx * 0.28,
        strokeWidth: strokeWidth * 0.68,
      );
    } else if (character == MihuuMascotCharacter.moonCat) {
      _drawCrescentMark(
        canvas,
        center: Offset(0, -headRy * 0.46),
        radius: headRx * 0.16,
      );
    } else if (character == MihuuMascotCharacter.strawberryCat) {
      _drawStrawberryClip(
        canvas,
        center: Offset(headRx * 0.42, -headRy * 0.78),
        size: headRx * 0.24,
        strokeWidth: strokeWidth * 0.65,
      );
    }

    // Cute rosy cheeks (moonCat gets soft dreamy lavender blush).
    final baseBlushAlpha = character == MihuuMascotCharacter.strawberryCat
        ? 0.76
        : (character == MihuuMascotCharacter.moonCat ? 0.34 : 0.62);
    final blushAlpha = (baseBlushAlpha + blushAmt * 0.28).clamp(0.0, 0.96);
    final blushPaint = Paint()..color = palette.blush.withValues(alpha: blushAlpha);
    final cheekX = headRx * 0.56;
    final cheekY = headRy * 0.22;
    final cheekW = character == MihuuMascotCharacter.strawberryCat
        ? headRx * 0.39
        : headRx * 0.33;
    final cheekH = headRy * 0.22;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-cheekX, cheekY),
        width: cheekW,
        height: cheekH,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cheekX, cheekY),
        width: cheekW,
        height: cheekH,
      ),
      blushPaint,
    );

    if (!isMini && character == MihuuMascotCharacter.strawberryCat) {
      final tickPaint = Paint()
        ..color = palette.nose.withValues(alpha: 0.55)
        ..strokeWidth = (strokeWidth * 0.6).clamp(0.8, 1.25)
        ..strokeCap = StrokeCap.round;
      for (final side in [-1.0, 1.0]) {
        final cx = cheekX * side;
        canvas.drawLine(
          Offset(cx - 2.0, cheekY + 1.5),
          Offset(cx - 0.6, cheekY - 1.5),
          tickPaint,
        );
        canvas.drawLine(
          Offset(cx + 1.0, cheekY + 1.5),
          Offset(cx + 2.4, cheekY - 1.5),
          tickPaint,
        );
      }
    }

    // Bear cream snout/muzzle behind nose & mouth.
    if (character == MihuuMascotCharacter.bear) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, headRy * 0.25),
          width: headRx * 0.72,
          height: headRy * 0.52,
        ),
        Paint()..color = palette.muzzle,
      );
    }

    // Eyes, nose, and mouth (continuous eyelid descent -> smooth `^ ^` arc).
    _drawEyes(
      canvas,
      headRx: headRx,
      headRy: headRy,
      closure: bearSquint ? 0.55 : smoothEyeClosure,
      strokeWidth: strokeWidth,
      pupilDilation: pet?.pupilDilation ?? 0.0,
      lookOffset: eyeLook,
    );
    _drawNoseAndMouth(
      canvas,
      headRx: headRx,
      headRy: headRy,
      smile: smileAmt,
      strokeWidth: strokeWidth,
      sniffOffset: isBear ? math.sin(pet?.sniffPhase ?? 0.0) * headRy * 0.028 * petIntensity : 0.0,
      tongueOut: isBear ? (pet?.tongueOut ?? 0.0) : 0.0,
    );

    // Distinct cat whiskers (push slightly forward when petted).
    if (!isMini && character != MihuuMascotCharacter.bear) {
      final whiskerLift = -headRy * 0.055 * whiskerAmt;
      final whiskerReach = 1.0 + 0.09 * whiskerAmt;
      final whiskerPaint = Paint()
        ..color = character == MihuuMascotCharacter.moonCat
            ? palette.accent.withValues(alpha: 0.65)
            : palette.outline.withValues(alpha: 0.52)
        ..strokeWidth = (strokeWidth * 0.60).clamp(0.75, 1.25)
        ..strokeCap = StrokeCap.round;
      for (final side in [-1.0, 1.0]) {
        if (character == MihuuMascotCharacter.moonCat) {
          // Longer sleek upward-tilted whiskers.
          canvas.drawLine(
            Offset(side * headRx * 0.74, headRy * 0.12),
            Offset(side * headRx * 1.18 * whiskerReach, headRy * -0.02 + whiskerLift),
            whiskerPaint,
          );
          canvas.drawLine(
            Offset(side * headRx * 0.76, headRy * 0.28),
            Offset(side * headRx * 1.14 * whiskerReach, headRy * 0.28 + whiskerLift * 0.6),
            whiskerPaint,
          );
        } else if (character == MihuuMascotCharacter.pastelCat) {
          canvas.drawLine(
            Offset(side * headRx * 0.76, headRy * 0.14),
            Offset(side * headRx * 1.10 * whiskerReach, headRy * 0.06 + whiskerLift),
            whiskerPaint,
          );
          canvas.drawLine(
            Offset(side * headRx * 0.78, headRy * 0.30),
            Offset(side * headRx * 1.08 * whiskerReach, headRy * 0.34 + whiskerLift * 0.5),
            whiskerPaint,
          );
        } else {
          // Short cute kitten whiskers.
          canvas.drawLine(
            Offset(side * headRx * 0.80, headRy * 0.18),
            Offset(side * headRx * 1.04 * whiskerReach, headRy * 0.13 + whiskerLift),
            whiskerPaint,
          );
          canvas.drawLine(
            Offset(side * headRx * 0.80, headRy * 0.32),
            Offset(side * headRx * 1.02 * whiskerReach, headRy * 0.34 + whiskerLift * 0.5),
            whiskerPaint,
          );
        }
      }
    }

    canvas.restore();

    // 3. Moon cat's softly orbiting tiny star!
    if (character == MihuuMascotCharacter.moonCat && !isMini) {
      final orbitX = centerX - headRx * 1.05 + math.cos(phase) * (w * 0.045);
      final orbitY = centerY - headRy * 0.72 + math.sin(phase) * (h * 0.065);
      final starPulse = 0.82 + 0.25 * math.sin(phase * 2.0);
      _drawMiniSparkle(
        canvas,
        Offset(orbitX, orbitY),
        (w * 0.068 * starPulse).clamp(2.8, 5.4),
        Paint()..color = palette.sparkle,
      );
    }

    // 4. Tiny paws resting along the bottom rim (alternate kneading when petted
    // or stepping when walking).
    if (clampedWalk > 0.0) {
      canvas.restore();
    }
    if (!isMini) {
      _drawPaws(
        canvas,
        centerX: centerX,
        bottomY: h - strokeWidth * 0.6,
        headRx: headRx,
        bobY: bobY * 0.25,
        strokeWidth: strokeWidth,
        kneadPhase: pet?.kneadPhase ?? 0.0,
        kneadIntensity: kneadAmt,
        walkPhase: walkPhase,
        walkIntensity: clampedWalk,
        walkDirection: walkDirection,
      );
    }

    // 5. Character-specific tap particles!
    if (tapProgress > 0 && tapProgress < 1) {
      _drawTapParticles(canvas, size, tapProgress);
    }
  }

  Path _buildFluffyKittenHeadPath(double rx, double ry) {
    final path = Path()
      ..moveTo(0, -ry)
      ..cubicTo(rx * 0.66, -ry, rx * 0.96, -ry * 0.56, rx * 0.96, -ry * 0.04)
      // Cute subtle fluffy cheek puff right.
      ..quadraticBezierTo(rx * 1.08, ry * 0.14, rx * 0.94, ry * 0.28)
      ..quadraticBezierTo(rx * 1.02, ry * 0.44, rx * 0.84, ry * 0.58)
      ..cubicTo(rx * 0.62, ry * 0.98, rx * 0.28, ry, 0, ry)
      ..cubicTo(-rx * 0.28, ry, -rx * 0.62, ry * 0.98, -rx * 0.84, ry * 0.58)
      // Cute subtle fluffy cheek puff left.
      ..quadraticBezierTo(-rx * 1.02, ry * 0.44, -rx * 0.94, ry * 0.28)
      ..quadraticBezierTo(-rx * 1.08, ry * 0.14, -rx * 0.96, -ry * 0.04)
      ..cubicTo(-rx * 0.96, -ry * 0.56, -rx * 0.66, -ry, 0, -ry)
      ..close();
    return path;
  }

  void _drawPastelCatTail(
    Canvas canvas, {
    required Offset base,
    required double scale,
    required double sway,
    required double strokeWidth,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(sway);

    final tailPath = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        8 * scale,
        -2 * scale,
        12 * scale,
        -12 * scale,
        5 * scale,
        -18 * scale,
      );

    canvas.drawPath(
      tailPath,
      Paint()
        ..color = palette.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.4 * scale + strokeWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = palette.furMain
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6 * scale
        ..strokeCap = StrokeCap.round,
    );
    // Warm peach calico tail tip.
    canvas.drawCircle(
      Offset(5 * scale, -18 * scale),
      2.35 * scale,
      Paint()..color = palette.accentSecondary,
    );
    canvas.restore();
  }

  void _drawMoonCatTail(
    Canvas canvas, {
    required Offset base,
    required double scale,
    required double sway,
    required double strokeWidth,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(sway);

    // Sleek long graceful S-curve tail with glowing gold tip.
    final tailPath = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        10 * scale,
        -1 * scale,
        6 * scale,
        -15 * scale,
        13 * scale,
        -22 * scale,
      );

    canvas.drawPath(
      tailPath,
      Paint()
        ..color = palette.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4 * scale + strokeWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = palette.furMain
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6 * scale
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(13 * scale, -22 * scale),
      2.1 * scale,
      Paint()..color = palette.accent,
    );
    canvas.restore();
  }

  void _drawStrawberryCatTail(
    Canvas canvas, {
    required Offset base,
    required double scale,
    required double sway,
    required double strokeWidth,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(sway);

    // Short stubby bouncy fluffy kitten tail!
    final tailPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(9 * scale, -4 * scale, 7 * scale, -11 * scale);

    canvas.drawPath(
      tailPath,
      Paint()
        ..color = palette.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.2 * scale + strokeWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = palette.furMain
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.4 * scale
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(7 * scale, -11 * scale),
      2.7 * scale,
      Paint()..color = palette.furShade,
    );
    canvas.restore();
  }

  void _drawPastelCatEars(
    Canvas canvas, {
    required double headRx,
    required double headRy,
    required double wiggleLeft,
    required double wiggleRight,
    required Paint fillPaint,
    required Paint outlinePaint,
  }) {
    for (final side in [-1.0, 1.0]) {
      final wiggle = side < 0 ? wiggleLeft : wiggleRight;
      canvas.save();
      canvas.translate(side * headRx * 0.56, -headRy * 0.62);
      canvas.rotate(side * (0.28 + wiggle));

      final earW = headRx * 0.52;
      final earH = headRy * 0.62;
      final outer = Path()
        ..moveTo(-earW * 0.52, earH * 0.16)
        ..quadraticBezierTo(-earW * 0.16, -earH * 0.92, 0, -earH * 0.84)
        ..quadraticBezierTo(earW * 0.16, -earH * 0.92, earW * 0.52, earH * 0.16)
        ..close();

      canvas.drawPath(
        outer,
        side > 0 ? (Paint()..color = palette.accentSecondary) : fillPaint,
      );
      canvas.drawPath(outer, outlinePaint);

      final inner = Path()
        ..moveTo(-earW * 0.28, earH * 0.06)
        ..quadraticBezierTo(0, -earH * 0.58, earW * 0.28, earH * 0.06)
        ..close();
      canvas.drawPath(inner, Paint()..color = palette.earInner);
      canvas.restore();
    }
  }

  void _drawMoonCatEars(
    Canvas canvas, {
    required double headRx,
    required double headRy,
    required double wiggleLeft,
    required double wiggleRight,
    required Paint fillPaint,
    required Paint outlinePaint,
  }) {
    // Tall slender pointed night-cat ears!
    for (final side in [-1.0, 1.0]) {
      final wiggle = side < 0 ? wiggleLeft : wiggleRight;
      canvas.save();
      canvas.translate(side * headRx * 0.52, -headRy * 0.64);
      canvas.rotate(side * (0.18 + wiggle));

      final earW = headRx * 0.48;
      final earH = headRy * 0.90;
      final outer = Path()
        ..moveTo(-earW * 0.50, earH * 0.16)
        ..quadraticBezierTo(-earW * 0.12, -earH * 0.72, 0, -earH * 0.92)
        ..quadraticBezierTo(earW * 0.18, -earH * 0.68, earW * 0.50, earH * 0.16)
        ..close();

      canvas.drawPath(outer, fillPaint);
      canvas.drawPath(outer, outlinePaint);

      final inner = Path()
        ..moveTo(-earW * 0.24, earH * 0.04)
        ..quadraticBezierTo(0, -earH * 0.64, earW * 0.24, earH * 0.04)
        ..close();
      canvas.drawPath(inner, Paint()..color = palette.earInner);
      canvas.restore();
    }
  }

  void _drawStrawberryCatEars(
    Canvas canvas, {
    required double headRx,
    required double headRy,
    required double wiggleLeft,
    required double wiggleRight,
    required Paint fillPaint,
    required Paint outlinePaint,
  }) {
    // Short stubby rounded kitten ears!
    for (final side in [-1.0, 1.0]) {
      final wiggle = side < 0 ? wiggleLeft : wiggleRight;
      canvas.save();
      canvas.translate(side * headRx * 0.58, -headRy * 0.60);
      canvas.rotate(side * (0.48 + wiggle));

      final earW = headRx * 0.48;
      final earH = headRy * 0.46;
      final outer = Path()
        ..moveTo(-earW * 0.52, earH * 0.20)
        ..quadraticBezierTo(-earW * 0.42, -earH * 0.85, 0, -earH * 0.88)
        ..quadraticBezierTo(earW * 0.42, -earH * 0.85, earW * 0.52, earH * 0.20)
        ..close();

      canvas.drawPath(outer, fillPaint);
      canvas.save();
      canvas.clipPath(outer);
      canvas.drawCircle(
        Offset(0, -earH * 0.72),
        earW * 0.44,
        Paint()..color = palette.furShade,
      );
      canvas.restore();
      canvas.drawPath(outer, outlinePaint);

      final inner = Path()
        ..moveTo(-earW * 0.26, earH * 0.08)
        ..quadraticBezierTo(0, -earH * 0.54, earW * 0.26, earH * 0.08)
        ..close();
      canvas.drawPath(inner, Paint()..color = palette.earInner);
      canvas.restore();
    }
  }

  void _drawBearEars(
    Canvas canvas, {
    required double headRx,
    required double headRy,
    required double wiggleLeft,
    required double wiggleRight,
    required Paint fillPaint,
    required Paint outlinePaint,
  }) {
    final earR = headRx * 0.34;
    for (final side in [-1.0, 1.0]) {
      final wiggle = side < 0 ? wiggleLeft : wiggleRight;
      final offset = Offset(
        side * headRx * 0.68,
        -headRy * 0.66 + (side < 0 ? wiggle * 4 : -wiggle * 4),
      );
      canvas.drawCircle(offset, earR, fillPaint);
      canvas.drawCircle(offset, earR, outlinePaint);
      canvas.drawCircle(
        offset.translate(0, earR * 0.08),
        earR * 0.56,
        Paint()..color = palette.earInner,
      );
    }
  }

  void _drawPastelRibbonBow(
    Canvas canvas, {
    required Offset center,
    required double size,
    required double strokeWidth,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.34);

    final bowPaint = Paint()..color = palette.accent;
    final outlinePaint = Paint()
      ..color = palette.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth.clamp(0.85, 1.4)
      ..strokeJoin = StrokeJoin.round;

    final leftLoop = Path()
      ..moveTo(0, 0)
      ..cubicTo(-size * 1.1, -size * 0.9, -size * 1.25, size * 0.55, 0, size * 0.15)
      ..close();
    final rightLoop = Path()
      ..moveTo(0, 0)
      ..cubicTo(size * 1.1, -size * 0.9, size * 1.25, size * 0.55, 0, size * 0.15)
      ..close();

    canvas.drawPath(leftLoop, bowPaint);
    canvas.drawPath(rightLoop, bowPaint);
    canvas.drawPath(leftLoop, outlinePaint);
    canvas.drawPath(rightLoop, outlinePaint);

    canvas.drawCircle(Offset.zero, size * 0.28, bowPaint);
    canvas.drawCircle(Offset.zero, size * 0.28, outlinePaint);
    canvas.restore();
  }

  void _drawCrescentMark(
    Canvas canvas, {
    required Offset center,
    required double radius,
  }) {
    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: center.translate(radius * 0.42, -radius * 0.20),
          radius: radius * 0.85,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, cutout);
    canvas.drawPath(crescent, Paint()..color = palette.accent);
  }

  void _drawStrawberryClip(
    Canvas canvas, {
    required Offset center,
    required double size,
    required double strokeWidth,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.28);

    // Cute tiny berry body.
    final berry = Path()
      ..moveTo(0, size * 0.95)
      ..cubicTo(-size * 0.95, size * 0.35, -size * 0.85, -size * 0.55, 0, -size * 0.45)
      ..cubicTo(size * 0.85, -size * 0.55, size * 0.95, size * 0.35, 0, size * 0.95)
      ..close();
    canvas.drawPath(berry, Paint()..color = palette.accent);

    // Tiny green leafy crown.
    final leafPaint = Paint()..color = palette.accentSecondary;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.32, -size * 0.48),
        width: size * 0.58,
        height: size * 0.32,
      ),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size * 0.32, -size * 0.48),
        width: size * 0.58,
        height: size * 0.32,
      ),
      leafPaint,
    );

    canvas.drawPath(
      berry,
      Paint()
        ..color = palette.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth.clamp(0.8, 1.35),
    );

    // Tiny golden seeds.
    final seedPaint = Paint()..color = const Color(0xFFFFF3CC);
    canvas.drawCircle(Offset(-size * 0.25, size * 0.05), size * 0.09, seedPaint);
    canvas.drawCircle(Offset(size * 0.25, size * 0.05), size * 0.09, seedPaint);
    canvas.drawCircle(Offset(0, size * 0.38), size * 0.09, seedPaint);
    canvas.restore();
  }

  void _drawEyes(
    Canvas canvas, {
    required double headRx,
    required double headRy,
    required double closure,
    required double strokeWidth,
    double pupilDilation = 0.0,
    Offset lookOffset = Offset.zero,
  }) {
    final eyeX = headRx * 0.36;
    final eyeY = character == MihuuMascotCharacter.moonCat
        ? headRy * 0.04
        : headRy * 0.02;
    final baseR = switch (character) {
      MihuuMascotCharacter.strawberryCat => headRx * 0.165,
      MihuuMascotCharacter.moonCat => headRx * 0.145,
      _ => headRx * 0.145,
    };
    final eyeR = (baseR * (1.0 + pupilDilation * 0.18)).clamp(1.8, 9.2);
    final c = closure.clamp(0.0, 1.0);

    // Phase 1 (0.0 -> 0.72): open eye with descending upper eyelid.
    final lidT = (c / 0.72).clamp(0.0, 1.0);
    // Phase 2 (0.58 -> 1.0): closed line smoothly curves upward into `^ ^`.
    final happyT = ((c - 0.58) / 0.42).clamp(0.0, 1.0);
    final eyeAlpha = (1.0 - ((c - 0.62) / 0.18).clamp(0.0, 1.0)).clamp(0.0, 1.0);

    final gazeX = lookOffset.dx.clamp(-1.0, 1.0) * eyeR * 0.24 * (1.0 - lidT * 0.6);
    final gazeY = lookOffset.dy.clamp(-1.0, 1.0) * eyeR * 0.18 * (1.0 - lidT * 0.6);

    for (final side in [-1.0, 1.0]) {
      final center = Offset(eyeX * side, eyeY);
      if (eyeAlpha > 0.02) {
        final eyeRect = Rect.fromCenter(
          center: center,
          width: eyeR * 1.88,
          height: eyeR * 2.08,
        );
        final eyeClip = Path()..addOval(eyeRect);
        canvas.save();
        canvas.clipPath(eyeClip);

        final eyePaint = Paint()
          ..color = palette.eyeColor.withValues(alpha: eyeAlpha);
        final shinePaint = Paint()
          ..color = (palette.eyeGlow ?? Colors.white).withValues(alpha: eyeAlpha);
        final pupilCenter = center.translate(gazeX, gazeY);

        canvas.drawOval(eyeRect, eyePaint);
        if (character == MihuuMascotCharacter.moonCat) {
          canvas.drawOval(
            Rect.fromCenter(
              center: pupilCenter,
              width: eyeR * 0.62,
              height: eyeR * 1.42,
            ),
            Paint()..color = palette.outline.withValues(alpha: eyeAlpha),
          );
          canvas.drawCircle(
            pupilCenter.translate(-eyeR * 0.28, -eyeR * 0.30),
            eyeR * 0.34,
            shinePaint,
          );
        } else {
          canvas.drawCircle(
            pupilCenter.translate(-eyeR * 0.28, -eyeR * 0.30),
            eyeR * 0.38,
            shinePaint,
          );
          canvas.drawCircle(
            pupilCenter.translate(eyeR * 0.28, eyeR * 0.32),
            eyeR * 0.18,
            shinePaint,
          );
          if (character == MihuuMascotCharacter.strawberryCat) {
            canvas.drawCircle(
              pupilCenter.translate(eyeR * 0.30, -eyeR * 0.24),
              eyeR * 0.15,
              shinePaint,
            );
          }
        }

        // Smooth descending upper eyelid in fur color.
        if (lidT > 0.01) {
          final lidHeight = eyeRect.height * lidT;
          canvas.drawRect(
            Rect.fromLTWH(
              eyeRect.left - 1,
              eyeRect.top - 1,
              eyeRect.width + 2,
              lidHeight + 1,
            ),
            Paint()..color = palette.furMain.withValues(alpha: eyeAlpha),
          );
        }
        canvas.restore();
      }

      // Continuous eyelid/happy-arc stroke (flat/slightly curved -> `^ ^`).
      if (lidT > 0.12 || happyT > 0.01) {
        final arcAlpha = ((lidT - 0.12) / 0.35).clamp(0.0, 1.0);
        final arcY = eyeY + eyeR * 0.18 - happyT * eyeR * 0.02;
        final ctrlY = eyeY + eyeR * (0.48 - 1.40 * happyT);
        final arcPaint = Paint()
          ..color = palette.eyeColor.withValues(alpha: arcAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (strokeWidth * (1.0 + 0.15 * happyT)).clamp(1.3, 2.8)
          ..strokeCap = StrokeCap.round;
        final path = Path()
          ..moveTo(center.dx - eyeR * 0.92, arcY)
          ..quadraticBezierTo(center.dx, ctrlY, center.dx + eyeR * 0.92, arcY);
        canvas.drawPath(path, arcPaint);
      }
    }
  }

  void _drawNoseAndMouth(
    Canvas canvas, {
    required double headRx,
    required double headRy,
    required double smile,
    required double strokeWidth,
    double sniffOffset = 0.0,
    double tongueOut = 0.0,
  }) {
    final isBear = character == MihuuMascotCharacter.bear;
    final noseY = (isBear ? headRy * 0.14 : headRy * 0.16) + sniffOffset;
    final noseW = isBear ? headRx * 0.22 : headRx * 0.15;
    final noseH = headRy * 0.125;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, noseY),
        width: noseW,
        height: noseH,
      ),
      Paint()..color = palette.nose,
    );

    final mouthPaint = Paint()
      ..color = character == MihuuMascotCharacter.moonCat
          ? palette.accent.withValues(alpha: 0.92)
          : palette.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = (strokeWidth * 0.82).clamp(1.0, 1.8)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final mouthW = character == MihuuMascotCharacter.strawberryCat
        ? headRx * 0.18
        : headRx * 0.145;
    final mouthTopY = noseY + noseH * 0.46;
    final baseDepth = character == MihuuMascotCharacter.strawberryCat
        ? headRy * 0.16
        : headRy * 0.11;
    final mouthDepth = baseDepth + (headRy * 0.22 - baseDepth) * smile.clamp(0.0, 1.0);

    final mouthPath = Path()
      ..moveTo(-mouthW, mouthTopY + mouthDepth * 0.15)
      ..quadraticBezierTo(
        -mouthW * 0.45,
        mouthTopY + mouthDepth,
        0,
        mouthTopY + mouthDepth * 0.1,
      )
      ..quadraticBezierTo(
        mouthW * 0.45,
        mouthTopY + mouthDepth,
        mouthW,
        mouthTopY + mouthDepth * 0.15,
      );
    canvas.drawPath(mouthPath, mouthPaint);

    // Honey bear's cute long tongue sticks out briefly when petted.
    if (isBear && tongueOut > 0.02) {
      final tongueLen = headRy * 0.28 * tongueOut;
      final tongueW = headRx * 0.11;
      final tongueRect = RRect.fromLTRBAndCorners(
        -tongueW * 0.5,
        mouthTopY + mouthDepth * 0.15,
        tongueW * 0.5,
        mouthTopY + mouthDepth * 0.15 + tongueLen,
        bottomLeft: Radius.circular(tongueW * 0.5),
        bottomRight: Radius.circular(tongueW * 0.5),
      );
      canvas.drawRRect(tongueRect, Paint()..color = const Color(0xFFF28B9C));
      canvas.drawRRect(
        tongueRect,
        Paint()
          ..color = palette.outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = (strokeWidth * 0.55).clamp(0.7, 1.2),
      );
    }
  }

  void _drawPaws(
    Canvas canvas, {
    required double centerX,
    required double bottomY,
    required double headRx,
    required double bobY,
    required double strokeWidth,
    double kneadPhase = 0.0,
    double kneadIntensity = 0.0,
    double walkPhase = 0.0,
    double walkIntensity = 0.0,
    double walkDirection = 1.0,
  }) {
    final pawRx = headRx * 0.22;
    final pawRy = headRx * 0.165;
    final fillPaint = Paint()..color = palette.furMain;
    final outlinePaint = Paint()
      ..color = palette.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final kneadWave = math.sin(kneadPhase + (side < 0 ? 0.0 : math.pi));
      final kneadY = kneadWave * pawRy * 0.55 * kneadIntensity;
      final kneadScaleY = 1.0 - kneadWave.abs() * 0.14 * kneadIntensity;
      final stepWave = math.sin(walkPhase + (side < 0 ? 0.0 : math.pi));
      final walkLift = math.max(0.0, stepWave) * pawRy * 0.85 * walkIntensity;
      final walkStrideX = stepWave * pawRx * 0.42 * walkIntensity * walkDirection;
      final pawCenter = Offset(
        centerX + side * headRx * 0.48 + walkStrideX,
        bottomY - pawRy * 0.65 + bobY + kneadY - walkLift,
      );
      final pawRect = Rect.fromCenter(
        center: pawCenter,
        width: pawRx * 2,
        height: pawRy * 2 * kneadScaleY,
      );
      canvas.drawOval(pawRect, fillPaint);
      canvas.drawOval(pawRect, outlinePaint);

      final padPaint = Paint()..color = palette.pawPad;
      canvas.drawCircle(
        pawCenter.translate(0, pawRy * 0.18),
        pawRy * 0.34,
        padPaint,
      );
      canvas.drawCircle(
        pawCenter.translate(-pawRx * 0.32, -pawRy * 0.22),
        pawRy * 0.18,
        padPaint,
      );
      canvas.drawCircle(
        pawCenter.translate(0, -pawRy * 0.34),
        pawRy * 0.18,
        padPaint,
      );
      canvas.drawCircle(
        pawCenter.translate(pawRx * 0.32, -pawRy * 0.22),
        pawRy * 0.18,
        padPaint,
      );
    }
  }

  void _drawTapParticles(Canvas canvas, Size size, double t) {
    final opacity = (1.0 - t).clamp(0.0, 1.0);
    final paint = Paint()..color = palette.sparkle.withValues(alpha: opacity);

    final centers = [
      Offset(size.width * 0.20, size.height * 0.24 - t * size.height * 0.46),
      Offset(size.width * 0.80, size.height * 0.20 - t * size.height * 0.54),
      Offset(size.width * 0.50, size.height * 0.08 - t * size.height * 0.42),
    ];

    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final r = (size.width * (i == 2 ? 0.068 : 0.052)).clamp(3.0, 6.2);
      switch (character) {
        case MihuuMascotCharacter.pastelCat:
          if (i == 1) {
            _drawMiniSparkle(canvas, c, r, paint);
          } else {
            _drawMiniHeart(canvas, c, r, paint);
          }
        case MihuuMascotCharacter.strawberryCat:
          _drawMiniHeart(canvas, c, r, paint);
        case MihuuMascotCharacter.moonCat:
        case MihuuMascotCharacter.bear:
        case MihuuMascotCharacter.none:
          _drawMiniSparkle(canvas, c, r, paint);
      }
    }
  }

  void _drawMiniHeart(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.7)
      ..cubicTo(
        c.dx - r * 1.4,
        c.dy - r * 0.2,
        c.dx - r * 0.7,
        c.dy - r * 1.3,
        c.dx,
        c.dy - r * 0.35,
      )
      ..cubicTo(
        c.dx + r * 0.7,
        c.dy - r * 1.3,
        c.dx + r * 1.4,
        c.dy - r * 0.2,
        c.dx,
        c.dy + r * 0.7,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawMiniSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MihuuMascotPainter oldDelegate) {
    return oldDelegate.character != character ||
        oldDelegate.pose != pose ||
        oldDelegate.idleProgress != idleProgress ||
        oldDelegate.tapProgress != tapProgress ||
        oldDelegate.showIdleTail != showIdleTail ||
        oldDelegate.petState != petState ||
        oldDelegate.walkPhase != walkPhase ||
        oldDelegate.walkIntensity != walkIntensity ||
        oldDelegate.walkDirection != walkDirection ||
        oldDelegate.palette.furMain != palette.furMain ||
        oldDelegate.palette.outline != palette.outline;
  }
}

