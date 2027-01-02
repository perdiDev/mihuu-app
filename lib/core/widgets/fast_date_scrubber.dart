import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';

/// Thin right-edge draggable scrollbar with a floating date bubble (e.g.
/// "14 Okt") for jumping rapidly through long transaction lists.
class FastDateScrubber extends StatefulWidget {
  const FastDateScrubber({
    super.key,
    required this.controller,
    required this.dateLabels,
    required this.child,
    this.minItemsToShow = 12,
    this.itemCount = 0,
  });

  final ScrollController controller;
  final List<String> dateLabels;
  final Widget child;
  final int minItemsToShow;
  final int itemCount;

  @override
  State<FastDateScrubber> createState() => _FastDateScrubberState();
}

class _FastDateScrubberState extends State<FastDateScrubber> {
  bool _isDragging = false;
  bool _isVisible = false;
  double _fraction = 0;
  String _currentLabel = '';
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant FastDateScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  String _labelForFraction(double fraction) {
    if (widget.dateLabels.isEmpty) return '';
    final idx = (fraction * (widget.dateLabels.length - 1))
        .round()
        .clamp(0, widget.dateLabels.length - 1);
    return widget.dateLabels[idx];
  }

  void _onScroll() {
    if (_isDragging || !widget.controller.hasClients) return;
    final position = widget.controller.position;
    if (position.maxScrollExtent <= 120) return;

    final nextFraction = (position.pixels / position.maxScrollExtent)
        .clamp(0.0, 1.0);
    setState(() {
      _fraction = nextFraction;
      _currentLabel = _labelForFraction(nextFraction);
      _isVisible = true;
    });
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted && !_isDragging) {
        setState(() => _isVisible = false);
      }
    });
  }

  void _onDragUpdate(double localDy, double trackHeight) {
    if (!widget.controller.hasClients || trackHeight <= 0) return;
    final position = widget.controller.position;
    if (position.maxScrollExtent <= 0) return;

    final nextFraction = (localDy / trackHeight).clamp(0.0, 1.0);
    final nextLabel = _labelForFraction(nextFraction);
    if (nextLabel != _currentLabel) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _isDragging = true;
      _isVisible = true;
      _fraction = nextFraction;
      _currentLabel = nextLabel;
    });
    widget.controller.jumpTo(position.maxScrollExtent * nextFraction);
  }

  void _onDragEnd() {
    setState(() => _isDragging = false);
    _scheduleHide();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    final enabled =
        widget.itemCount >= widget.minItemsToShow && widget.dateLabels.isNotEmpty;

    if (!enabled) return widget.child;

    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 12,
          bottom: 12,
          right: 2,
          width: 32,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final trackHeight = constraints.maxHeight;
              final thumbHeight = _isDragging ? 52.0 : 40.0;
              final thumbTop =
                  ((trackHeight - thumbHeight) * _fraction).clamp(0.0, trackHeight);

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: (d) =>
                    _onDragUpdate(d.localPosition.dy, trackHeight),
                onVerticalDragUpdate: (d) =>
                    _onDragUpdate(d.localPosition.dy, trackHeight),
                onVerticalDragEnd: (_) => _onDragEnd(),
                onVerticalDragCancel: _onDragEnd,
                child: AnimatedOpacity(
                  opacity: _isVisible || _isDragging ? 1.0 : 0.35,
                  duration: const Duration(milliseconds: 180),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: thumbTop,
                        right: 2,
                        child: Container(
                          width: _isDragging ? 7 : 5,
                          height: thumbHeight,
                          decoration: BoxDecoration(
                            color: _isDragging
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      if (_isDragging && _currentLabel.isNotEmpty)
                        Positioned(
                          top: (thumbTop - 2).clamp(
                            0.0,
                            (trackHeight - 34).clamp(0.0, double.infinity),
                          ),
                          right: 22,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: ds.cardBackground,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.45),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              _currentLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
