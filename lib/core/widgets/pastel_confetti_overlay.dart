import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Displays a lightweight pastel confetti shower when [triggerCount] increments.
class PastelConfettiOverlay extends StatefulWidget {
  const PastelConfettiOverlay({
    super.key,
    required this.child,
    required this.triggerCount,
  });

  final Widget child;
  final int triggerCount;

  @override
  State<PastelConfettiOverlay> createState() => _PastelConfettiOverlayState();
}

class _PastelConfettiOverlayState extends State<PastelConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_ConfettiPiece> _pieces;
  final _random = Random(2026);

  static const _palette = [
    Color(0xFFF9B4C3),
    Color(0xFFA8E6CF),
    Color(0xFFFFE599),
    Color(0xFFB5D8FA),
    Color(0xFFD9C2F0),
    Color(0xFFFFC2A1),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _pieces = _generatePieces();
  }

  @override
  void didUpdateWidget(covariant PastelConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount > oldWidget.triggerCount) {
      _pieces = _generatePieces();
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_ConfettiPiece> _generatePieces() {
    return List.generate(46, (i) {
      return _ConfettiPiece(
        xFraction: _random.nextDouble(),
        startY: -0.05 - _random.nextDouble() * 0.25,
        speed: 0.9 + _random.nextDouble() * 0.9,
        swayAmplitude: 0.02 + _random.nextDouble() * 0.05,
        swayFreq: 2.0 + _random.nextDouble() * 3.0,
        rotationSpeed: (_random.nextDouble() - 0.5) * 10.0,
        size: 6 + _random.nextDouble() * 6,
        color: _palette[i % _palette.length],
        isCircle: i % 3 == 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                if (!_controller.isAnimating && _controller.value == 0) {
                  return const SizedBox.shrink();
                }
                if (_controller.isCompleted) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  painter: _ConfettiPainter(
                    progress: _controller.value,
                    pieces: _pieces,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.xFraction,
    required this.startY,
    required this.speed,
    required this.swayAmplitude,
    required this.swayFreq,
    required this.rotationSpeed,
    required this.size,
    required this.color,
    required this.isCircle,
  });

  final double xFraction;
  final double startY;
  final double speed;
  final double swayAmplitude;
  final double swayFreq;
  final double rotationSpeed;
  final double size;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.pieces,
  });

  final double progress;
  final List<_ConfettiPiece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = progress > 0.72 ? (1.0 - (progress - 0.72) / 0.28) : 1.0;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in pieces) {
      final t = progress * p.speed;
      final y = (p.startY + t * 1.25) * size.height;
      if (y > size.height + 20) continue;
      final x = (p.xFraction + sin(t * pi * p.swayFreq) * p.swayAmplitude) *
          size.width;
      paint.color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.rotationSpeed);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
