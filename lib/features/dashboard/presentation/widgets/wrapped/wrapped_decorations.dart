import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/mihuu_design_system.dart';
import '../../../../../core/widgets/mihuu_animated_mascot.dart';
import 'wrapped_scrapbook_theme.dart';

/// Decorative semi-transparent washi tape strip.
class WashiTape extends StatelessWidget {
  const WashiTape({
    super.key,
    required this.color,
    this.width = 76,
    this.height = 20,
    this.angle = -0.08,
  });

  final Color color;
  final double width;
  final double height;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(3),
          border: Border.symmetric(
            vertical: BorderSide(
              color: Colors.white.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small sparkle accent for scrapbook slides.
class SparkleSticker extends StatelessWidget {
  const SparkleSticker({
    super.key,
    required this.color,
    this.size = 20,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons.sparkle,
      size: size,
      color: color.withValues(alpha: 0.65),
    );
  }
}

/// Placeholder slot for a Mihuu illustration asset until the PNGs are added.
/// Animates in smoothly unless reduced motion is enabled.
class MihuuPoseSlot extends StatelessWidget {
  const MihuuPoseSlot({
    super.key,
    required this.accent,
    required this.poseLabel,
    required this.assetName,
    this.size = 148,
    this.isActive = true,
  });

  final Color accent;
  final String poseLabel;
  final String assetName;
  final double size;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final themeMascot =
        Theme.of(context).extension<MihuuDesignSystem>()?.mascotCharacter ??
            MihuuMascotCharacter.none;
    final resolvedMascot = themeMascot == MihuuMascotCharacter.none
        ? MihuuMascotCharacter.pastelCat
        : themeMascot;

    final child = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: MihuuAnimatedMascot(
          character: resolvedMascot,
          pose: MihuuMascotPose.miniBadge,
          size: size * 0.68,
          animate: !reduceMotion && isActive,
          interactive: false,
        ),
      ),
    );

    if (reduceMotion) return child;

    return TweenAnimationBuilder<double>(
      key: ValueKey('${assetName}_$isActive'),
      tween: Tween<double>(begin: isActive ? 0.84 : 1.0, end: 1.0),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, scale, widget) => Transform.scale(
        scale: scale,
        child: Opacity(
          opacity: ((scale - 0.84) / 0.16).clamp(0.4, 1.0),
          child: widget,
        ),
      ),
      child: child,
    );
  }
}

/// Counts an integer currency value up smoothly unless reduced motion is on.
class CountUpAmountText extends StatelessWidget {
  const CountUpAmountText({
    super.key,
    required this.target,
    required this.formatter,
    required this.style,
    this.isActive = true,
  });

  final int target;
  final String Function(int value) formatter;
  final TextStyle? style;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || !isActive) {
      return Text(formatter(target), style: style, maxLines: 1);
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey('count_${target}_$isActive'),
      tween: Tween<double>(begin: 0, end: target.toDouble()),
      duration: const Duration(milliseconds: 780),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(formatter(value.round()), style: style, maxLines: 1);
      },
    );
  }
}

/// Top story-style progress bar. Users can tap any segment to jump.
class WrappedStoryProgressBar extends StatelessWidget {
  const WrappedStoryProgressBar({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.onTapSegment,
    this.activeColor = WrappedPalette.roseTitle,
  });

  final int count;
  final int currentIndex;
  final ValueChanged<int> onTapSegment;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTapSegment(i),
              child: Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 0 : 3,
                  right: i == count - 1 ? 0 : 3,
                  top: 8,
                  bottom: 8,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: i <= currentIndex
                        ? activeColor
                        : WrappedPalette.bodyInk.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Lightweight one-shot confetti overlay for the final recap slide.
class WrappedConfettiOverlay extends StatefulWidget {
  const WrappedConfettiOverlay({super.key, required this.play});

  final bool play;

  @override
  State<WrappedConfettiOverlay> createState() => _WrappedConfettiOverlayState();
}

class _WrappedConfettiOverlayState extends State<WrappedConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _hasPlayed = false;

  static final List<_ConfettiPiece> _pieces = List.generate(26, (i) {
    final rng = math.Random(42 + i * 17);
    const colors = [
      WrappedPalette.roseTitle,
      WrappedPalette.peachTitle,
      WrappedPalette.mintTitle,
      WrappedPalette.lilacTitle,
      Color(0xFFF6A5B8),
      Color(0xFFF7BE8A),
    ];
    return _ConfettiPiece(
      xFraction: rng.nextDouble(),
      startDelay: rng.nextDouble() * 0.25,
      speed: 0.65 + rng.nextDouble() * 0.55,
      drift: (rng.nextDouble() - 0.5) * 34,
      size: 6 + rng.nextDouble() * 6,
      color: colors[i % colors.length],
      rotation: rng.nextDouble() * math.pi * 2,
    );
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybePlay();
  }

  @override
  void didUpdateWidget(covariant WrappedConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) {
      _maybePlay();
    }
  }

  void _maybePlay() {
    if (!widget.play || _hasPlayed) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _hasPlayed = true;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.value == 0 || _controller.value >= 1) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              pieces: _pieces,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.xFraction,
    required this.startDelay,
    required this.speed,
    required this.drift,
    required this.size,
    required this.color,
    required this.rotation,
  });

  final double xFraction;
  final double startDelay;
  final double speed;
  final double drift;
  final double size;
  final Color color;
  final double rotation;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.pieces});

  final double progress;
  final List<_ConfettiPiece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final localT = ((progress - p.startDelay) / (1 - p.startDelay))
          .clamp(0.0, 1.0);
      if (localT <= 0) continue;
      final opacity = (1.0 - localT).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: opacity * 0.9);
      final x = p.xFraction * size.width + math.sin(localT * math.pi * 2) * p.drift;
      final y = -16 + localT * p.speed * (size.height * 0.85);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + localT * 5.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
