import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/mihuu_ui.dart';
import 'balance_summary_card.dart';

class BalanceDeckItem {
  const BalanceDeckItem({
    required this.id,
    required this.title,
    required this.monthLabel,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
    this.badgeIcon,
    this.accentColor,
    this.incomeLabel,
    this.expenseLabel,
    this.incomeIcon,
    this.expenseIcon,
    this.showFlowSigns = true,
    this.swapFlowColors = false,
  });

  /// `null` represents the combined "Semua" card.
  final int? id;
  final String title;
  final String monthLabel;
  final int balance;
  final int totalIncome;
  final int totalExpense;
  final IconData? badgeIcon;
  final Color? accentColor;
  final String? incomeLabel;
  final String? expenseLabel;
  final IconData? incomeIcon;
  final IconData? expenseIcon;
  final bool showFlowSigns;
  final bool swapFlowColors;
}

class StackedBalanceCardDeck extends StatefulWidget {
  const StackedBalanceCardDeck({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelectedIndexChanged,
    this.onTapCard,
    this.onTapIncome,
    this.onTapExpense,
    this.reduceMotion = false,
  });

  final List<BalanceDeckItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelectedIndexChanged;
  final VoidCallback? onTapCard;
  final VoidCallback? onTapIncome;
  final VoidCallback? onTapExpense;
  final bool reduceMotion;

  @override
  State<StackedBalanceCardDeck> createState() => _StackedBalanceCardDeckState();
}

class _StackedBalanceCardDeckState extends State<StackedBalanceCardDeck>
    with SingleTickerProviderStateMixin {
  static const _depth1OffsetY = 11.0;
  static const _depth2OffsetY = 20.0;
  static const _depth1Scale = 0.94;
  static const _depth2Scale = 0.88;
  static const _depth3Scale = 0.84;
  static const _stackBottomReserve = 20.0;
  static const _commitThresholdRatio = 0.22;
  static const _commitVelocity = 420.0;

  late final AnimationController _controller;
  Animation<double>? _offsetAnimation;
  double _dragPx = 0.0;
  double _cardWidth = 360.0;
  int? _pendingIndex;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 310),
    )..addListener(_onAnimationTick);
  }

  @override
  void dispose() {
    _controller.removeListener(_onAnimationTick);
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationTick() {
    final anim = _offsetAnimation;
    if (anim == null) return;
    setState(() {
      _dragPx = anim.value;
    });
  }

  int get _activeIndex {
    if (widget.items.isEmpty) return 0;
    return widget.selectedIndex.clamp(0, widget.items.length - 1);
  }

  void _animateTo({
    required double targetPx,
    int? commitIndex,
  }) {
    if (widget.reduceMotion) {
      setState(() {
        _dragPx = 0.0;
        _isAnimating = false;
        _pendingIndex = null;
      });
      if (commitIndex != null && commitIndex != _activeIndex) {
        HapticFeedback.selectionClick();
        widget.onSelectedIndexChanged(commitIndex);
      }
      return;
    }

    _controller.stop();
    _pendingIndex = commitIndex;
    _isAnimating = true;
    final remaining = (targetPx - _dragPx).abs();
    final fraction = (_cardWidth > 0 ? remaining / _cardWidth : 1.0)
        .clamp(0.45, 1.0);
    _controller.duration = Duration(
      milliseconds: (300 * fraction).round(),
    );

    _offsetAnimation = Tween<double>(
      begin: _dragPx,
      end: targetPx,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward(from: 0.0).whenComplete(() {
      if (!mounted) return;
      final nextIndex = _pendingIndex;
      setState(() {
        _dragPx = 0.0;
        _isAnimating = false;
        _pendingIndex = null;
      });
      if (nextIndex != null && nextIndex != _activeIndex) {
        HapticFeedback.selectionClick();
        widget.onSelectedIndexChanged(nextIndex);
      }
    });
  }

  void _handleDragStart(DragStartDetails details) {
    if (widget.items.length <= 1) return;
    if (_isAnimating) {
      _controller.stop();
      _isAnimating = false;
      _pendingIndex = null;
    }
  }

  int _wrapIndex(int index) {
    final len = widget.items.length;
    if (len == 0) return 0;
    return ((index % len) + len) % len;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (widget.items.length <= 1) return;
    final delta = details.primaryDelta ?? 0.0;
    final next = _dragPx + delta;

    setState(() {
      _dragPx = next.clamp(-_cardWidth, _cardWidth);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (widget.items.length <= 1) return;
    final vx = details.primaryVelocity ?? 0.0;
    final threshold = _cardWidth * _commitThresholdRatio;

    if (_dragPx < -threshold || vx < -_commitVelocity) {
      _animateTo(
        targetPx: -_cardWidth,
        commitIndex: _wrapIndex(_activeIndex + 1),
      );
      return;
    }

    if (_dragPx > threshold || vx > _commitVelocity) {
      _animateTo(
        targetPx: _cardWidth,
        commitIndex: _wrapIndex(_activeIndex + 1),
      );
      return;
    }

    _animateTo(targetPx: 0.0);
  }

  void _handleDragCancel() {
    if (widget.items.length <= 1 || _dragPx == 0.0) return;
    _animateTo(targetPx: 0.0);
  }

  void _jumpToIndex(int index) {
    if (index == _activeIndex || _isAnimating) return;
    if (widget.reduceMotion) {
      HapticFeedback.selectionClick();
      widget.onSelectedIndexChanged(index);
      return;
    }
    if ((index - _activeIndex).abs() == 1) {
      final targetPx = index > _activeIndex ? -_cardWidth : _cardWidth;
      _animateTo(targetPx: targetPx, commitIndex: index);
    } else {
      HapticFeedback.selectionClick();
      widget.onSelectedIndexChanged(index);
    }
  }

  Widget _buildCard(
    BalanceDeckItem item, {
    required bool isFront,
    required bool interactive,
  }) {
    final card = BalanceSummaryCard(
      monthLabel: item.monthLabel,
      balance: item.balance,
      totalIncome: item.totalIncome,
      totalExpense: item.totalExpense,
      title: item.title,
      badgeIcon: item.badgeIcon,
      accentColor: item.accentColor,
      incomeLabel: item.incomeLabel,
      expenseLabel: item.expenseLabel,
      incomeIcon: item.incomeIcon,
      expenseIcon: item.expenseIcon,
      showFlowSigns: item.showFlowSigns,
      swapFlowColors: item.swapFlowColors,
      enableTiltSheen: isFront && !widget.reduceMotion,
      onTapIncome: interactive ? widget.onTapIncome : null,
      onTapExpense: interactive ? widget.onTapExpense : null,
    );

    final wrapped = RepaintBoundary(child: card);
    if (!interactive || widget.onTapCard == null) {
      return IgnorePointer(child: wrapped);
    }
    return MihuuPressable(
      pressedScale: 0.985,
      onTap: widget.onTapCard,
      child: wrapped,
    );
  }

  Widget _buildTransformedCard({
    required BalanceDeckItem item,
    required double translateX,
    required double translateY,
    required double scale,
    required double rotation,
    required double opacity,
    required bool isFront,
    required bool interactive,
  }) {
    final safeOpacity = opacity.clamp(0.0, 1.0);
    if (safeOpacity <= 0.01) return const SizedBox.shrink();

    return Transform.translate(
      offset: Offset(translateX, translateY),
      child: Transform.rotate(
        angle: widget.reduceMotion ? 0.0 : rotation,
        alignment: Alignment.bottomCenter,
        child: Transform.scale(
          scale: scale,
          alignment: Alignment.bottomCenter,
          child: Opacity(
            opacity: safeOpacity,
            child: _buildCard(
              item,
              isFront: isFront,
              interactive: interactive,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) return const SizedBox.shrink();

    final activeIndex = _activeIndex;
    if (items.length == 1) {
      return _buildCard(items.first, isFront: true, interactive: true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 360.0;
        _cardWidth = width;

        final t = (_dragPx / width).clamp(-1.0, 1.0);
        final p = t.abs();
        final isDragging = p > 0.001;

        final layers = <Widget>[];
        final len = items.length;

        // Swiping left or right sends the front card to the back, so the stack
        // count and promotion behind it always stay consistent.
        if (len > 3 && isDragging) {
          layers.add(
            Positioned.fill(
              bottom: _stackBottomReserve,
              child: _buildTransformedCard(
                item: items[_wrapIndex(activeIndex + 3)],
                translateX: 0,
                translateY: lerpDouble(_depth2OffsetY + 6, _depth2OffsetY, p)!,
                scale: lerpDouble(_depth3Scale, _depth2Scale, p)!,
                rotation: 0,
                opacity: lerpDouble(0.0, 0.45, p)!,
                isFront: false,
                interactive: false,
              ),
            ),
          );
        }

        if (len > 2) {
          layers.add(
            Positioned.fill(
              bottom: _stackBottomReserve,
              child: _buildTransformedCard(
                item: items[_wrapIndex(activeIndex + 2)],
                translateX: 0,
                translateY: lerpDouble(_depth2OffsetY, _depth1OffsetY, p)!,
                scale: lerpDouble(_depth2Scale, _depth1Scale, p)!,
                rotation: 0,
                opacity: lerpDouble(0.45, 0.78, p)!,
                isFront: false,
                interactive: false,
              ),
            ),
          );
        }

        if (len > 1) {
          layers.add(
            Positioned.fill(
              bottom: _stackBottomReserve,
              child: _buildTransformedCard(
                item: items[_wrapIndex(activeIndex + 1)],
                translateX: 0,
                translateY: lerpDouble(_depth1OffsetY, 0.0, p)!,
                scale: lerpDouble(_depth1Scale, 1.0, p)!,
                rotation: 0,
                opacity: lerpDouble(0.78, 1.0, p)!,
                isFront: false,
                interactive: false,
              ),
            ),
          );
        }

        layers.add(
          Padding(
            padding: const EdgeInsets.only(bottom: _stackBottomReserve),
            child: _buildTransformedCard(
              item: items[activeIndex],
              translateX: t * width * 0.96,
              translateY: 0,
              scale: lerpDouble(1.0, 0.97, p)!,
              rotation: t * 0.045,
              opacity: lerpDouble(1.0, 0.72, p)!,
              isFront: p < 0.05,
              interactive: p < 0.05,
            ),
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: _handleDragStart,
              onHorizontalDragUpdate: _handleDragUpdate,
              onHorizontalDragEnd: _handleDragEnd,
              onHorizontalDragCancel: _handleDragCancel,
              child: Stack(
                clipBehavior: Clip.none,
                children: layers,
              ),
            ),
            const SizedBox(height: 6),
            _DeckIndicatorRow(
              items: items,
              activeIndex: activeIndex,
              onSelect: _jumpToIndex,
              reduceMotion: widget.reduceMotion,
            ),
          ],
        );
      },
    );
  }
}

class _DeckIndicatorRow extends StatelessWidget {
  const _DeckIndicatorRow({
    required this.items,
    required this.activeIndex,
    required this.onSelect,
    required this.reduceMotion,
  });

  final List<BalanceDeckItem> items;
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeItem = items[activeIndex];
    final activeColor = activeItem.accentColor ?? theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: i == activeIndex ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == activeIndex
                        ? activeColor
                        : theme.colorScheme.onSurface.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
