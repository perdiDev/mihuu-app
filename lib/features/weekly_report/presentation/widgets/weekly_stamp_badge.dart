import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';

/// Tilted double-border ink stamp showcasing the Mihuu mascot and weekly grade.
class WeeklyStampBadge extends StatelessWidget {
  const WeeklyStampBadge({
    super.key,
    required this.label,
    required this.stampColor,
    required this.surfaceColor,
    required this.mascotCharacter,
  });

  final String label;
  final Color stampColor;
  final Color surfaceColor;
  final MihuuMascotCharacter mascotCharacter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final readableInk = ContrastHelper.ensureReadable(
      background: surfaceColor,
      preferred: stampColor,
    );
    final resolvedMascot = mascotCharacter == MihuuMascotCharacter.none
        ? MihuuMascotCharacter.pastelCat
        : mascotCharacter;

    return Transform.rotate(
      angle: -0.055,
      child: CustomPaint(
        painter: _InkStampBorderPainter(color: readableInk),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.fromLTRB(18, 12, 22, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 44,
                child: Center(
                  child: MihuuAnimatedMascot(
                    character: resolvedMascot,
                    pose: MihuuMascotPose.miniBadge,
                    size: 44,
                    animate: true,
                    interactive: false,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: readableInk,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InkStampBorderPainter extends CustomPainter {
  const _InkStampBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(
      rect.deflate(1.5),
      const Radius.circular(14),
    );
    final inner = RRect.fromRectAndRadius(
      rect.deflate(6),
      const Radius.circular(10),
    );

    final bgPaint = Paint()..color = color.withValues(alpha: 0.08);
    canvas.drawRRect(outer, bgPaint);

    final outerStroke = Paint()
      ..color = color.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(outer, outerStroke);

    final innerStroke = Paint()
      ..color = color.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(inner, innerStroke);

    // Deterministic speckles mimic subtle ink texture without external assets.
    final speckPaint = Paint()..color = color.withValues(alpha: 0.16);
    final rng = math.Random(42);
    for (var i = 0; i < 36; i++) {
      final dx = 6 + rng.nextDouble() * math.max(1, size.width - 12);
      final dy = 6 + rng.nextDouble() * math.max(1, size.height - 12);
      final radius = 0.6 + rng.nextDouble() * 0.9;
      canvas.drawCircle(Offset(dx, dy), radius, speckPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _InkStampBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
