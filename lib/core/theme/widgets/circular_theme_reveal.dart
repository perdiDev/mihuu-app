import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts a full-screen circular reveal transition when switching themes.
/// Captures the outgoing frame and clips it away with an expanding circle
/// originating at the user's tap position.
class CircularThemeRevealScope extends StatefulWidget {
  const CircularThemeRevealScope({
    super.key,
    required this.child,
    this.reduceMotion = false,
    this.duration = const Duration(milliseconds: 480),
  });

  final Widget child;
  final bool reduceMotion;
  final Duration duration;

  static CircularThemeRevealScopeState? of(BuildContext context) {
    return context.findAncestorStateOfType<CircularThemeRevealScopeState>();
  }

  @override
  State<CircularThemeRevealScope> createState() =>
      CircularThemeRevealScopeState();
}

class CircularThemeRevealScopeState extends State<CircularThemeRevealScope>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller;
  ui.Image? _previousSnapshot;
  Offset _origin = Offset.zero;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          _clearSnapshot();
        }
      });
  }

  @override
  void didUpdateWidget(covariant CircularThemeRevealScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _previousSnapshot?.dispose();
    _previousSnapshot = null;
    super.dispose();
  }

  void _clearSnapshot() {
    if (!mounted) return;
    final old = _previousSnapshot;
    setState(() => _previousSnapshot = null);
    old?.dispose();
  }

  /// Triggers a circular reveal from [globalOrigin] while running [applyChange].
  Future<void> revealFrom(Offset globalOrigin, VoidCallback applyChange) async {
    final disableAnim =
        widget.reduceMotion || MediaQuery.disableAnimationsOf(context);
    if (disableAnim || _capturing) {
      applyChange();
      return;
    }

    final renderObject = _boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary || !renderObject.hasSize) {
      applyChange();
      return;
    }

    _capturing = true;
    try {
      final localOrigin = renderObject.globalToLocal(globalOrigin);
      final pixelRatio = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 2.0);
      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      if (!mounted) {
        image.dispose();
        return;
      }

      _previousSnapshot?.dispose();
      setState(() {
        _previousSnapshot = image;
        _origin = localOrigin;
      });

      applyChange();
      _controller.forward(from: 0);
    } on Object catch (_) {
      applyChange();
      _clearSnapshot();
    } finally {
      _capturing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _previousSnapshot;
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (snapshot != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final progress = Curves.easeInOutCubic.transform(
                    _controller.value,
                  );
                  return ClipPath(
                    clipper: _InvertedCircleClipper(
                      center: _origin,
                      progress: progress,
                    ),
                    child: RawImage(
                      image: snapshot,
                      fit: BoxFit.cover,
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

class _InvertedCircleClipper extends CustomClipper<Path> {
  const _InvertedCircleClipper({
    required this.center,
    required this.progress,
  });

  final Offset center;
  final double progress;

  @override
  Path getClip(Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (progress <= 0) return full;

    final maxRadius = _distanceToFarthestCorner(center, size);
    final radius = maxRadius * progress;
    final hole = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    return Path.combine(PathOperation.difference, full, hole);
  }

  double _distanceToFarthestCorner(Offset origin, Size size) {
    final dx = math.max(origin.dx, size.width - origin.dx);
    final dy = math.max(origin.dy, size.height - origin.dy);
    return math.sqrt(dx * dx + dy * dy);
  }

  @override
  bool shouldReclip(covariant _InvertedCircleClipper oldClipper) {
    return oldClipper.progress != progress || oldClipper.center != center;
  }
}
