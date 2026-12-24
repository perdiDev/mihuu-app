import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';

enum RadialFabAction {
  scanReceipt,
  income,
  transfer,
}

/// Minimalist FAB that records an expense on normal tap, and opens quick radial
/// actions when long-pressed and dragged:
/// - Left: Scan Struk
/// - Right: Pemasukan
/// - Up: Transfer Dompet
class RadialSwipeFab extends StatefulWidget {
  const RadialSwipeFab({
    super.key,
    required this.onTapExpense,
    required this.onScanReceipt,
    required this.onAddIncome,
    required this.onTransfer,
    this.scanLabel = 'Scan',
    this.transferLabel = 'Transfer',
    this.incomeLabel = 'Masuk',
    this.semanticsLabel =
        'Ketuk untuk pengeluaran, tahan dan geser untuk aksi cepat',
  });

  final VoidCallback onTapExpense;
  final VoidCallback onScanReceipt;
  final VoidCallback onAddIncome;
  final VoidCallback onTransfer;
  final String scanLabel;
  final String transferLabel;
  final String incomeLabel;
  final String semanticsLabel;

  @override
  State<RadialSwipeFab> createState() => _RadialSwipeFabState();
}

class _RadialSwipeFabState extends State<RadialSwipeFab> {
  static const double _triggerDistance = 36;
  bool _isDragging = false;
  RadialFabAction? _hoveredAction;

  RadialFabAction? _resolveAction(Offset delta) {
    if (delta.distance < _triggerDistance) return null;
    // The FAB sits in the bottom-right corner, so all three bubbles fan out
    // toward left, up-left, and up to stay on screen.
    if (delta.dx < -_triggerDistance && delta.dy < -_triggerDistance) {
      return RadialFabAction.income;
    }
    if (delta.dy < -_triggerDistance && delta.dy.abs() >= delta.dx.abs()) {
      return RadialFabAction.transfer;
    }
    if (delta.dx < -_triggerDistance) {
      return RadialFabAction.scanReceipt;
    }
    return null;
  }

  void _onLongPressStart(LongPressStartDetails _) {
    HapticFeedback.mediumImpact();
    setState(() {
      _isDragging = true;
      _hoveredAction = null;
    });
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    final nextAction = _resolveAction(details.offsetFromOrigin);
    if (nextAction != _hoveredAction) {
      if (nextAction != null) {
        HapticFeedback.selectionClick();
      }
      setState(() => _hoveredAction = nextAction);
    }
  }

  void _onLongPressCancel() {
    if (!_isDragging && _hoveredAction == null) return;
    setState(() {
      _isDragging = false;
      _hoveredAction = null;
    });
  }

  void _onLongPressEnd(LongPressEndDetails _) {
    final chosen = _hoveredAction;
    setState(() {
      _isDragging = false;
      _hoveredAction = null;
    });
    switch (chosen) {
      case RadialFabAction.scanReceipt:
        HapticFeedback.lightImpact();
        widget.onScanReceipt();
      case RadialFabAction.income:
        HapticFeedback.lightImpact();
        widget.onAddIncome();
      case RadialFabAction.transfer:
        HapticFeedback.lightImpact();
        widget.onTransfer();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.buttonRadius * 1.15).clamp(16.0, 22.0);
    final isHardOffset = ds.shadowStyle == MihuuShadowStyle.hardOffset;

    return SizedBox(
      width: 210,
      height: 150,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomRight,
        children: [
          if (_isDragging) ...[
            Positioned(
              right: 76,
              bottom: 6,
              child: _RadialBubble(
                icon: LucideIcons.scanLine,
                label: widget.scanLabel,
                active: _hoveredAction == RadialFabAction.scanReceipt,
              ),
            ),
            Positioned(
              right: 4,
              bottom: 76,
              child: _RadialBubble(
                icon: LucideIcons.arrowLeftRight,
                label: widget.transferLabel,
                active: _hoveredAction == RadialFabAction.transfer,
              ),
            ),
            Positioned(
              right: 76,
              bottom: 72,
              child: _RadialBubble(
                icon: LucideIcons.trendingUp,
                label: widget.incomeLabel,
                active: _hoveredAction == RadialFabAction.income,
              ),
            ),
          ],
          GestureDetector(
            onTap: widget.onTapExpense,
            onLongPressStart: _onLongPressStart,
            onLongPressMoveUpdate: _onLongPressMoveUpdate,
            onLongPressEnd: _onLongPressEnd,
            onLongPressCancel: _onLongPressCancel,
            child: Semantics(
              button: true,
              label: widget.semanticsLabel,
              child: AnimatedScale(
                scale: _isDragging ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(radius),
                    border: isHardOffset
                        ? Border.all(
                            color: ds.cardBorder,
                            width: ds.borderWidth,
                          )
                        : null,
                    boxShadow: isHardOffset
                        ? [
                            BoxShadow(
                              color: ds.shadowColor,
                              blurRadius: 0,
                              offset: const Offset(3, 3),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: ds.shadowColor.withValues(alpha: 0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                  ),
                  child: Icon(
                    _isDragging && _hoveredAction != null
                        ? switch (_hoveredAction!) {
                            RadialFabAction.scanReceipt => LucideIcons.scanLine,
                            RadialFabAction.income => LucideIcons.trendingUp,
                            RadialFabAction.transfer =>
                              LucideIcons.arrowLeftRight,
                          }
                        : LucideIcons.plus,
                    color: ds.onPrimarySafe,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadialBubble extends StatelessWidget {
  const _RadialBubble({
    required this.icon,
    required this.label,
    required this.active,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return AnimatedScale(
      scale: active ? 1.18 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutCubic,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? theme.colorScheme.primary : ds.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? theme.colorScheme.primary
                : ds.cardBorder.withValues(alpha: 0.8),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: active ? 0.18 : 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? ds.onPrimarySafe : theme.colorScheme.onSurface,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: active ? ds.onPrimarySafe : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
