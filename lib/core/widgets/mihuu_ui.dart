import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../services/feedback_config.dart';
import '../services/sound_effects_service.dart';
import '../theme/mihuu_design_system.dart';
import 'mihuu_animated_mascot.dart';

enum MihuuButtonVariant { primary, secondary, soft, ghost, danger }

/// Tactile press wrapper with subtle scale and opacity feedback (no ripple).
class MihuuPressable extends StatefulWidget {
  const MihuuPressable({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.pressedScale = 0.97,
    this.pressedOpacity = 0.86,
    this.enabled = true,
    this.feedbackComponent = FeedbackComponent.button,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final double pressedScale;
  final double pressedOpacity;
  final bool enabled;
  final FeedbackComponent? feedbackComponent;

  @override
  State<MihuuPressable> createState() => _MihuuPressableState();
}

class _MihuuPressableState extends State<MihuuPressable> {
  bool _pressed = false;

  bool get _interactive => widget.enabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (!_interactive || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    final component = widget.feedbackComponent;
    if (component != null) {
      try {
        final container = ProviderScope.containerOf(context, listen: false);
        final config = container.read(feedbackConfigProvider);
        container.read(soundEffectsServiceProvider).playFeedback(component, config);
      } on StateError {
        HapticFeedback.selectionClick();
      }
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _interactive ? _handleTap : null,
      onTapDown: _interactive ? (_) => _setPressed(true) : null,
      onTapUp: _interactive ? (_) => _setPressed(false) : null,
      onTapCancel: _interactive ? () => _setPressed(false) : null,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: !_interactive
              ? 0.45
              : (_pressed ? widget.pressedOpacity : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Minimalist button with zero Material chrome or ink ripple.
class MihuuButton extends StatelessWidget {
  const MihuuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = MihuuButtonVariant.primary,
    this.height = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
    this.expand = false,
    this.alignment = Alignment.center,
    this.borderRadius,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final MihuuButtonVariant variant;
  final double height;
  final EdgeInsetsGeometry padding;
  final bool expand;
  final AlignmentGeometry alignment;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = borderRadius ?? ds.buttonRadius;
    final isHardOffset = ds.shadowStyle == MihuuShadowStyle.hardOffset;
    final isEnabled = onPressed != null;

    final (bg, fg, borderColor, borderWidth) = switch (variant) {
      MihuuButtonVariant.primary => (
          theme.colorScheme.primary,
          ds.onPrimarySafe,
          isHardOffset ? ds.cardBorder : Colors.transparent,
          isHardOffset ? ds.borderWidth : 0.0,
        ),
      MihuuButtonVariant.secondary => (
          ds.cardBackground,
          theme.colorScheme.onSurface,
          ds.cardBorder.withValues(alpha: isHardOffset ? 1.0 : 0.72),
          isHardOffset ? ds.borderWidth : 1.0,
        ),
      MihuuButtonVariant.soft => (
          theme.colorScheme.primary.withValues(alpha: 0.11),
          theme.colorScheme.primary,
          Colors.transparent,
          0.0,
        ),
      MihuuButtonVariant.ghost => (
          Colors.transparent,
          theme.colorScheme.onSurfaceVariant,
          Colors.transparent,
          0.0,
        ),
      MihuuButtonVariant.danger => (
          ds.expenseColor,
          Colors.white,
          Colors.transparent,
          0.0,
        ),
    };

    final box = Container(
      height: height,
      width: expand ? double.infinity : null,
      padding: padding,
      alignment: alignment,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: borderWidth > 0
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
        boxShadow: variant == MihuuButtonVariant.primary && isHardOffset && isEnabled
            ? [
                BoxShadow(
                  color: ds.shadowColor,
                  blurRadius: 0,
                  offset: const Offset(2.5, 2.5),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: alignment == Alignment.centerLeft
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 4),
            Icon(trailingIcon, size: 17, color: fg),
          ],
        ],
      ),
    );

    return MihuuPressable(
      onTap: onPressed,
      enabled: isEnabled,
      feedbackComponent: FeedbackComponent.button,
      child: box,
    );
  }
}

/// Compact minimalist icon button without Material splash.
class MihuuIconButton extends StatelessWidget {
  const MihuuIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 38,
    this.iconSize = 19,
    this.color,
    this.backgroundColor,
    this.bordered = true,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? backgroundColor;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.buttonRadius * 0.78).clamp(10.0, 14.0);

    final button = MihuuPressable(
      onTap: onPressed,
      pressedScale: 0.92,
      feedbackComponent: FeedbackComponent.iconButton,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? ds.cardBackground.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(radius),
          border: bordered
              ? Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.6),
                  width: 1,
                )
              : null,
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: color ?? theme.colorScheme.onSurface,
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Minimalist selectable pill chip (replaces Material ChoiceChip).
class MihuuChip extends StatelessWidget {
  const MihuuChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedBackground,
    this.selectedForeground,
    this.unselectedBackground,
    this.selectedBorderColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? selectedBackground;
  final Color? selectedForeground;
  final Color? unselectedBackground;
  final Color? selectedBorderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final bg = selected
        ? (selectedBackground ?? theme.colorScheme.primary)
        : (unselectedBackground ?? ds.cardBackground.withValues(alpha: 0.8));
    final fg = selected
        ? (selectedForeground ?? ds.onPrimarySafe)
        : theme.colorScheme.onSurfaceVariant;
    final border = selected
        ? (selectedBorderColor ?? bg)
        : ds.cardBorder.withValues(alpha: 0.62);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.95,
      feedbackComponent: FeedbackComponent.chip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: selected ? 1.2 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clean top header bar (replaces default Material AppBar).
class MihuuHeader extends StatelessWidget {
  const MihuuHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.onBack,
    this.backTooltip = 'Kembali',
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 10),
    this.titleFontSize = 22,
    this.subtitleFontSize,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final String backTooltip;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final double titleFontSize;
  final double? subtitleFontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPop = showBack || (Navigator.of(context).canPop());

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ] else if (showBack || (onBack != null && canPop)) ...[
              MihuuIconButton(
                icon: LucideIcons.chevronLeft,
                iconSize: 18,
                size: 38,
                tooltip: backTooltip,
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.15,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: subtitleFontSize,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Clean flat text field with external label (replaces Material floating label box).
class MihuuTextField extends StatefulWidget {
  const MihuuTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.focusNode,
    this.prefixIcon,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.sentences,
    this.textInputAction,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final FocusNode? focusNode;
  final IconData? prefixIcon;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final ValueChanged<String>? onChanged;

  @override
  State<MihuuTextField> createState() => _MihuuTextFieldState();
}

class _MihuuTextFieldState extends State<MihuuTextField> {
  FocusNode? _ownedFocus;
  bool _focused = false;

  FocusNode get _effectiveFocus => widget.focusNode ?? _ownedFocus!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _ownedFocus = FocusNode();
    }
    _effectiveFocus.addListener(_handleFocusChange);
    _focused = _effectiveFocus.hasFocus;
  }

  @override
  void didUpdateWidget(covariant MihuuTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocus)?.removeListener(_handleFocusChange);
      if (widget.focusNode == null) {
        _ownedFocus ??= FocusNode();
      } else {
        _ownedFocus?.dispose();
        _ownedFocus = null;
      }
      _effectiveFocus.addListener(_handleFocusChange);
      _focused = _effectiveFocus.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveFocus.removeListener(_handleFocusChange);
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted && _focused != _effectiveFocus.hasFocus) {
      setState(() => _focused = _effectiveFocus.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            widget.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: _focused
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: ds.cardBackground.withValues(alpha: _focused ? 1.0 : 0.78),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: _focused
                  ? theme.colorScheme.primary
                  : ds.cardBorder.withValues(alpha: 0.62),
              width: _focused ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.prefixIcon != null) ...[
                Padding(
                  padding: EdgeInsets.only(top: widget.maxLines > 1 ? 12 : 0),
                  child: Icon(
                    widget.prefixIcon,
                    size: 18,
                    color: _focused
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _effectiveFocus,
                  maxLines: widget.maxLines,
                  textCapitalization: widget.textCapitalization,
                  textInputAction: widget.textInputAction,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  obscureText: widget.obscureText,
                  onChanged: widget.onChanged,
                  cursorColor: theme.colorScheme.primary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.65),
                    ),
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Minimalist floating pill or circular icon-only FAB (replaces Material FloatingActionButton).
class MihuuFab extends StatelessWidget {
  const MihuuFab({
    super.key,
    this.label,
    this.tooltip,
    required this.icon,
    required this.onPressed,
    this.secondary = false,
  });

  final String? label;
  final String? tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isHardOffset = ds.shadowStyle == MihuuShadowStyle.hardOffset;
    final hasLabel = label != null && label!.isNotEmpty;

    final bgColor = secondary ? ds.cardBackground : theme.colorScheme.primary;
    final fgColor = secondary
        ? theme.colorScheme.onSurface
        : ds.onPrimarySafe;
    final iconColor = secondary ? theme.colorScheme.primary : ds.onPrimarySafe;
    final size = secondary ? 46.0 : 54.0;

    final content = MihuuPressable(
      onTap: onPressed,
      pressedScale: 0.94,
      feedbackComponent: FeedbackComponent.fab,
      child: Container(
        width: hasLabel ? null : size,
        height: hasLabel ? (secondary ? 44 : 48) : size,
        padding: hasLabel
            ? EdgeInsets.symmetric(horizontal: secondary ? 16 : 18)
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          border: isHardOffset
              ? Border.all(color: ds.cardBorder, width: ds.borderWidth)
              : secondary
              ? Border.all(color: ds.cardBorder.withValues(alpha: 0.9))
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
                    color: secondary
                        ? ds.shadowColor.withValues(
                            alpha: ds.shadowColor.a * 0.65,
                          )
                        : theme.colorScheme.primary.withValues(alpha: 0.28),
                    blurRadius: secondary ? 16 : 18,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: hasLabel
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: secondary ? 18 : 19, color: iconColor),
                  const SizedBox(width: 7),
                  Text(
                    label!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : Center(
                child: Icon(icon, size: secondary ? 21 : 25, color: iconColor),
              ),
      ),
    );

    final semanticLabel = tooltip ?? label;
    if (semanticLabel != null && semanticLabel.isNotEmpty) {
      return Tooltip(
        message: semanticLabel,
        child: Semantics(
          label: semanticLabel,
          button: true,
          child: content,
        ),
      );
    }
    return content;
  }
}

/// Minimalist subtle loading indicator.
class MihuuLoader extends StatelessWidget {
  const MihuuLoader({super.key, this.size = 24, this.strokeWidth = 2.2});

  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
        color: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
      ),
    );
  }
}

class MihuuNavItem {
  const MihuuNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Sleek floating minimalist bottom navigation dock (replaces Material NavigationBar).
class MihuuBottomNav extends StatelessWidget {
  const MihuuBottomNav({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
    this.showLabels = false,
  });

  final int currentIndex;
  final List<MihuuNavItem> items;
  final ValueChanged<int> onTap;
  final bool showLabels;

  /// Distance from the bottom safe area edge to the top of the floating dock pill (12 margin + 62 height).
  static const double visualHeight = 74.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isHardOffset = ds.shadowStyle == MihuuShadowStyle.hardOffset;

    final isCompact = items.length >= 6;
    final horizontalMargin = isCompact ? 12.0 : 20.0;
    final hasMascot = ds.mascotCharacter != MihuuMascotCharacter.none;
    final safeIndex = items.isEmpty ? 0 : currentIndex.clamp(0, items.length - 1);
    final alignX = items.length <= 1
        ? 0.0
        : -1.0 + (2.0 * safeIndex / (items.length - 1));

    final navPill = Container(
      height: 62,
      padding: EdgeInsets.all(isCompact ? 5 : 6),
      decoration: BoxDecoration(
        color: ds.cardBackground.withValues(alpha: isDark ? 0.94 : 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: isHardOffset ? 1.0 : 0.65),
          width: isHardOffset ? ds.borderWidth : 1,
        ),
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
                  color: ds.shadowColor.withValues(
                    alpha: ds.shadowColor.a * 0.65,
                  ),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _MihuuNavTile(
                item: items[i],
                selected: i == currentIndex,
                showLabel: showLabels,
                compact: isCompact,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalMargin, 4, horizontalMargin, 12),
        child: hasMascot
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  navPill,
                  Positioned(
                    top: -22,
                    left: isCompact ? 14 : 20,
                    right: isCompact ? 14 : 20,
                    child: AnimatedAlign(
                      alignment: Alignment(alignX, 1.0),
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutBack,
                      child: MihuuAnimatedMascot(
                        character: ds.mascotCharacter,
                        pose: MihuuMascotPose.perched,
                        size: 31,
                      ),
                    ),
                  ),
                ],
              )
            : navPill,
      ),
    );
  }
}

class _MihuuNavTile extends StatelessWidget {
  const _MihuuNavTile({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.compact,
    required this.onTap,
  });

  final MihuuNavItem item;
  final bool selected;
  final bool showLabel;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final activeBg = theme.colorScheme.primary.withValues(
      alpha: isDark ? 0.22 : 0.12,
    );
    final fg = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      child: MihuuPressable(
        onTap: onTap,
        pressedScale: 0.94,
        feedbackComponent: FeedbackComponent.navTab,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          height: double.infinity,
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? item.activeIcon : item.icon,
                size: showLabel ? (compact ? 18 : 20) : (compact ? 20 : 22),
                color: fg,
              ),
              if (showLabel) ...[
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: compact ? 9.5 : 10.5,
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean minimalist confirmation dialog (replaces Material AlertDialog).
Future<bool> showMihuuConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String cancelLabel = 'Batal',
  String confirmLabel = 'Hapus',
  bool destructive = true,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup dialog',
    barrierColor: Colors.black.withValues(alpha: 0.32),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, _) {
      final theme = Theme.of(dialogContext);
      final ds = MihuuDesignSystem.of(dialogContext);
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            decoration: BoxDecoration(
              color: ds.cardBackground,
              borderRadius: BorderRadius.circular(ds.cardRadius.clamp(18, 26)),
              border: Border.all(
                color: ds.cardBorder.withValues(alpha: 0.8),
                width: ds.borderWidth,
              ),
              boxShadow: ds.cardShadows,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: MihuuButton(
                        label: cancelLabel,
                        variant: MihuuButtonVariant.secondary,
                        height: 44,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: MihuuButton(
                        label: confirmLabel,
                        variant: destructive
                            ? MihuuButtonVariant.danger
                            : MihuuButtonVariant.primary,
                        height: 44,
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
  return result ?? false;
}

/// Sleek floating minimalist toast (replaces default SnackBar appearance).
/// Defaults to 5 seconds when an undo/action callback is provided.
void showMihuuToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final theme = Theme.of(context);
  final ds = MihuuDesignSystem.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final bg = isDark ? ds.cardBackground : theme.colorScheme.onSurface;
  final fg = isDark ? theme.colorScheme.onSurface : theme.colorScheme.surface;
  final hasAction = actionLabel != null && onAction != null;
  final resolvedDuration =
      duration ?? Duration(seconds: hasAction ? 5 : 3);

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        padding: EdgeInsets.zero,
        duration: resolvedDuration,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: isDark
                ? Border.all(color: ds.cardBorder.withValues(alpha: 0.8))
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 12),
                MihuuPressable(
                  onTap: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    onAction();
                  },
                  child: Text(
                    actionLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
}
