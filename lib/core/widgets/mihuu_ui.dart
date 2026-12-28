import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../services/feedback_config.dart';
import '../services/sound_effects_service.dart';
import '../theme/mihuu_design_system.dart';
import 'mihuu_animated_mascot.dart';
import 'mihuu_reminder_owl.dart';

enum MihuuButtonVariant { primary, secondary, soft, ghost, danger }

enum MihuuToastType { info, success, warning, error, expense, income }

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
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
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
    this.hasReminder = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;

  /// When true, displays a special peeking reminder character above this tab
  /// to signal something important is waiting to be opened (e.g. Weekly Report).
  final bool hasReminder;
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final activeBg = theme.colorScheme.primary.withValues(
            alpha: isDark ? 0.22 : 0.12,
          );
          final tileWidth =
              items.isEmpty ? 0.0 : constraints.maxWidth / items.length;
          return Stack(
            children: [
              if (items.isNotEmpty)
                AnimatedAlign(
                  alignment: Alignment(alignX, 0),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: tileWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: activeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              Row(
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
            ],
          );
        },
      ),
    );

    final hasAnyReminder = items.any((item) => item.hasReminder);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalMargin, 4, horizontalMargin, 12),
        child: (hasMascot || hasAnyReminder)
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  // Reminder owls sit BEHIND the navbar pill so only the upper
                  // half of their body peeks over the top rim.
                  for (var i = 0; i < items.length; i++)
                    if (items[i].hasReminder)
                      Positioned(
                        top: -31,
                        left: isCompact ? 12 : 18,
                        right: isCompact ? 12 : 18,
                        child: Align(
                          alignment: Alignment(
                            items.length <= 1
                                ? 0.0
                                : -1.0 + (2.0 * i / (items.length - 1)),
                            1.0,
                          ),
                          child: ValueListenableBuilder<bool>(
                            valueListenable: mihuuMascotModalOpen,
                            builder: (context, modalOpen, child) {
                              return AnimatedOpacity(
                                opacity: modalOpen ? 0.0 : 1.0,
                                duration: const Duration(milliseconds: 140),
                                child: IgnorePointer(child: child),
                              );
                            },
                            child: const MihuuReminderOwl(
                              size: 54,
                              pose: MihuuReminderOwlPose.climbingPeek,
                            ),
                          ),
                        ),
                      ),
                  navPill,
                  // Gripping wing-paw rendered ON TOP of the navbar rim so the
                  // owl looks like it is holding onto the edge while climbing.
                  for (var i = 0; i < items.length; i++)
                    if (items[i].hasReminder)
                      Positioned(
                        top: -3,
                        left: isCompact ? 12 : 18,
                        right: isCompact ? 12 : 18,
                        child: Align(
                          alignment: Alignment(
                            items.length <= 1
                                ? 0.0
                                : -1.0 + (2.0 * i / (items.length - 1)),
                            1.0,
                          ),
                          child: ValueListenableBuilder<bool>(
                            valueListenable: mihuuMascotModalOpen,
                            builder: (context, modalOpen, child) {
                              return AnimatedOpacity(
                                opacity: modalOpen ? 0.0 : 1.0,
                                duration: const Duration(milliseconds: 120),
                                child: IgnorePointer(child: child),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.only(right: 22),
                              child: MihuuReminderOwlGripPaw(
                                width: 13,
                                height: 7,
                              ),
                            ),
                          ),
                        ),
                      ),
                  if (hasMascot)
                    Positioned(
                      top: -22,
                      left: isCompact ? 14 : 20,
                      right: isCompact ? 14 : 20,
                      child: AnimatedAlign(
                        alignment: Alignment(alignX, 1.0),
                        duration: const Duration(milliseconds: 340),
                        curve: Curves.easeOutBack,
                        child: ValueListenableBuilder<bool>(
                          valueListenable: mihuuMascotModalOpen,
                          builder: (context, modalOpen, child) {
                            return AnimatedOpacity(
                              opacity: modalOpen ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 120),
                              child: IgnorePointer(
                                ignoring: modalOpen,
                                child: child,
                              ),
                            );
                          },
                          child: MihuuAnimatedMascot(
                            character: ds.mascotCharacter,
                            pose: MihuuMascotPose.perched,
                            size: 31,
                          ),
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
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.0 : 0.92,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: Icon(
                  selected ? item.activeIcon : item.icon,
                  size: showLabel ? (compact ? 18 : 20) : (compact ? 20 : 22),
                  color: fg,
                ),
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

OverlayEntry? _activeMihuuToastEntry;

void _clearActiveMihuuToast() {
  final previous = _activeMihuuToastEntry;
  _activeMihuuToastEntry = null;
  if (previous != null && previous.mounted) {
    previous.remove();
  }
}

/// Immediately dismisses any currently visible top toast overlay.
void clearActiveMihuuToast() => _clearActiveMihuuToast();

/// Sleek floating gradient notification displayed at the top of the screen.
/// Uses the root [Overlay] so it stays visible above modal sheets and keypads.
void showMihuuToast(
  BuildContext context,
  String message, {
  String? title,
  MihuuToastType? type,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final theme = Theme.of(context);
  final ds = MihuuDesignSystem.of(context);
  final resolvedType = type ?? _inferMihuuToastType(message);
  final hasAction = actionLabel != null && onAction != null;
  final resolvedDuration =
      duration ?? Duration(seconds: hasAction ? 5 : 3);

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: resolvedDuration,
          content: Text(title != null ? '$title — $message' : message),
        ),
      );
    return;
  }

  _clearActiveMihuuToast();

  final style = _resolveMihuuToastStyle(resolvedType, theme, ds);

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) {
      return _MihuuTopToast(
        message: message,
        title: title,
        style: style,
        duration: resolvedDuration,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismissed: () {
          if (_activeMihuuToastEntry == entry) {
            entry.remove();
            _activeMihuuToastEntry = null;
          }
        },
      );
    },
  );

  _activeMihuuToastEntry = entry;
  overlay.insert(entry);
}

class _MihuuToastStyle {
  const _MihuuToastStyle({
    required this.accentColor,
    required this.gradient,
    required this.borderColor,
    required this.titleColor,
    required this.messageColor,
    required this.icon,
    required this.isDark,
  });

  final Color accentColor;
  final LinearGradient gradient;
  final Color borderColor;
  final Color titleColor;
  final Color messageColor;
  final IconData icon;
  final bool isDark;
}

MihuuToastType _inferMihuuToastType(String message) {
  final lower = message.toLowerCase();
  const errorKeywords = [
    'gagal',
    'error',
    'tidak valid',
    'wajib',
    'tidak boleh',
    'belum cocok',
    'failed',
    'invalid',
    'required',
    'cannot',
    'couldn\'t',
    'could not',
  ];
  for (final keyword in errorKeywords) {
    if (lower.contains(keyword)) return MihuuToastType.error;
  }

  const warningKeywords = [
    'perhatian',
    'peringatan',
    'belum ada',
    'tidak ditemukan',
    'konfirmasi',
    'batas',
    'duplikat',
    'warning',
    'missing',
    'not found',
    'limit',
    'empty',
  ];
  for (final keyword in warningKeywords) {
    if (lower.contains(keyword)) return MihuuToastType.warning;
  }

  const successKeywords = [
    'tersimpan',
    'berhasil',
    'disimpan',
    'diperbarui',
    'dihapus',
    'dipulihkan',
    'dipindahkan',
    'disalin',
    'ditambahkan',
    'diterapkan',
    'dikembalikan',
    'dibersihkan',
    'disematkan',
    'dilepas',
    'selesai',
    'saved',
    'updated',
    'deleted',
    'restored',
    'moved',
    'copied',
    'added',
    'applied',
    'cleared',
    'pinned',
    'unpinned',
    'done',
    'success',
    'enabled',
    'disabled',
  ];
  for (final keyword in successKeywords) {
    if (lower.contains(keyword)) return MihuuToastType.success;
  }

  return MihuuToastType.info;
}

_MihuuToastStyle _resolveMihuuToastStyle(
  MihuuToastType type,
  ThemeData theme,
  MihuuDesignSystem ds,
) {
  final isDark = theme.brightness == Brightness.dark;
  final (accent, icon) = switch (type) {
    MihuuToastType.success => (ds.incomeColor, LucideIcons.circleCheck),
    MihuuToastType.income => (ds.incomeColor, LucideIcons.arrowDownLeft),
    MihuuToastType.expense => (ds.expenseColor, LucideIcons.arrowUpRight),
    MihuuToastType.warning => (Colors.amber.shade700, LucideIcons.triangleAlert),
    MihuuToastType.error => (theme.colorScheme.error, LucideIcons.circleAlert),
    MihuuToastType.info => (
        theme.colorScheme.primary,
        LucideIcons.sparkles,
      ),
  };

  final cardBase = isDark ? ds.cardBackground : Colors.white;
  final tintedTop = Color.alphaBlend(
    accent.withValues(alpha: isDark ? 0.22 : 0.14),
    cardBase,
  );
  final midFade = Color.alphaBlend(
    accent.withValues(alpha: isDark ? 0.06 : 0.03),
    cardBase,
  );

  return _MihuuToastStyle(
    accentColor: accent,
    gradient: LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      stops: const [0.0, 0.42, 0.85],
      colors: [tintedTop, midFade, cardBase],
    ),
    borderColor: accent.withValues(alpha: isDark ? 0.42 : 0.28),
    titleColor: theme.colorScheme.onSurface,
    messageColor: theme.colorScheme.onSurfaceVariant,
    icon: icon,
    isDark: isDark,
  );
}

class _MihuuTopToast extends StatefulWidget {
  const _MihuuTopToast({
    required this.message,
    required this.style,
    required this.duration,
    required this.onDismissed,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final _MihuuToastStyle style;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  @override
  State<_MihuuTopToast> createState() => _MihuuTopToastState();
}

class _MihuuTopToastState extends State<_MihuuTopToast>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _progressController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  double _dragOffsetY = 0;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final curved = CurvedAnimation(
      parent: _entryController,
      curve: const Cubic(0.22, 1, 0.36, 1),
      reverseCurve: Curves.easeInCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(curved);
    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0, 0.7, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(curved);

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _dismiss();
        }
      });

    _entryController.forward();
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    _progressController.stop();
    await _entryController.reverse();
    if (!mounted) return;
    widget.onDismissed();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final theme = Theme.of(context);
    final style = widget.style;
    final accent = style.accentColor;
    final isDark = style.isDark;
    final hasAction = widget.actionLabel != null && widget.onAction != null;
    final hasTitle = widget.title != null && widget.title!.trim().isNotEmpty;

    return Positioned(
      top: topInset + 10,
      left: 14,
      right: 14,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Transform.translate(
                  offset: Offset(0, _dragOffsetY),
                  child: GestureDetector(
                    onVerticalDragUpdate: (details) {
                      if (details.delta.dy < 0 || _dragOffsetY < 0) {
                        setState(() {
                          _dragOffsetY = (_dragOffsetY + details.delta.dy)
                              .clamp(-80.0, 0.0);
                        });
                      }
                    },
                    onVerticalDragEnd: (details) {
                      if (_dragOffsetY < -24 ||
                          (details.primaryVelocity ?? 0) < -240) {
                        _dismiss();
                      } else {
                        setState(() => _dragOffsetY = 0);
                      }
                    },
                    child: Material(
                      type: MaterialType.transparency,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: style.gradient,
                          border: Border.all(
                            color: style.borderColor,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(
                                alpha: isDark ? 0.18 : 0.12,
                              ),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.28 : 0.07,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18.8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  13,
                                  12,
                                  11,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: accent.withValues(
                                          alpha: isDark ? 0.20 : 0.11,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: accent.withValues(
                                            alpha: isDark ? 0.30 : 0.18,
                                          ),
                                        ),
                                      ),
                                      child: Icon(
                                        style.icon,
                                        size: 19,
                                        color: accent,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (hasTitle) ...[
                                            Text(
                                              widget.title!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelLarge
                                                  ?.copyWith(
                                                color: style.titleColor,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                          ],
                                          Text(
                                            widget.message,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: hasTitle
                                                  ? style.messageColor
                                                  : style.titleColor,
                                              fontWeight: hasTitle
                                                  ? FontWeight.w500
                                                  : FontWeight.w600,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (hasAction) ...[
                                      const SizedBox(width: 10),
                                      MihuuPressable(
                                        onTap: () {
                                          widget.onAction?.call();
                                          _dismiss();
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(
                                              alpha: isDark ? 0.20 : 0.11,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: accent.withValues(
                                                alpha: 0.25,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            widget.actionLabel!,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: accent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ] else ...[
                                      const SizedBox(width: 8),
                                      MihuuPressable(
                                        onTap: _dismiss,
                                        child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Icon(
                                            LucideIcons.x,
                                            size: 16,
                                            color: style.messageColor
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              AnimatedBuilder(
                                animation: _progressController,
                                builder: (context, _) {
                                  final remaining =
                                      (1.0 - _progressController.value)
                                          .clamp(0.0, 1.0);
                                  return SizedBox(
                                    height: 3,
                                    width: double.infinity,
                                    child: ColoredBox(
                                      color: accent.withValues(
                                        alpha: isDark ? 0.14 : 0.08,
                                      ),
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: remaining,
                                        child: ColoredBox(
                                          color: accent.withValues(
                                            alpha: isDark ? 0.65 : 0.50,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
