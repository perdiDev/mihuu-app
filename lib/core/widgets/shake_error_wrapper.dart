import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Wraps a form field with a gentle horizontal shake animation and optional
/// error border highlight whenever [shakeToken] increments.
class ShakeErrorWrapper extends StatefulWidget {
  const ShakeErrorWrapper({
    super.key,
    required this.child,
    required this.shakeToken,
    this.highlighted = false,
    this.borderRadius = 14,
  });

  final Widget child;
  final int shakeToken;
  final bool highlighted;
  final double borderRadius;

  @override
  State<ShakeErrorWrapper> createState() => _ShakeErrorWrapperState();
}

class _ShakeErrorWrapperState extends State<ShakeErrorWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void didUpdateWidget(covariant ShakeErrorWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeToken != oldWidget.shakeToken && widget.shakeToken > 0) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        final dx = math.sin(t * math.pi * 4) * (1 - t) * 7.0;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: widget.highlighted
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: errorColor.withValues(alpha: 0.78),
                      width: 1.5,
                    ),
                  )
                : null,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
