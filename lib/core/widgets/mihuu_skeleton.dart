import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/presentation/providers/user_profile_provider.dart';
import '../theme/mihuu_design_system.dart';

/// Animated theme-aware shimmer block that respects the active card radius,
/// border palette, and user's reduce-motion preference.
class MihuuSkeletonBox extends StatefulWidget {
  const MihuuSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius,
  });

  final double? width;
  final double height;
  final double? radius;

  @override
  State<MihuuSkeletonBox> createState() => _MihuuSkeletonBoxState();
}

class _MihuuSkeletonBoxState extends State<MihuuSkeletonBox>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller?.stop();
      _controller?.dispose();
      _controller = null;
      return;
    }
    _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final effectiveRadius = widget.radius ?? (ds.cardRadius * 0.55);
    final baseColor = theme.colorScheme.onSurface.withValues(alpha: 0.065);
    final highlightColor = theme.colorScheme.onSurface.withValues(alpha: 0.13);

    final box = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(effectiveRadius),
      ),
    );

    final ctrl = _controller;
    if (ctrl == null) return box;

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final t = ctrl.value * 2.0 - 0.5;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(effectiveRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.4 + t * 2.2, 0),
              end: Alignment(-0.2 + t * 2.2, 0),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton placeholder matching the Analytics / Dashboard card layout.
class MihuuAnalyticsSkeleton extends ConsumerWidget {
  const MihuuAnalyticsSkeleton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ds = MihuuDesignSystem.of(context);
    final reduceMotion = ref.watch(
      userProfileProvider.select((s) => s.reduceMotion),
    );

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduceMotion || MediaQuery.disableAnimationsOf(context),
      ),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          _SkeletonCardShell(
            radius: ds.cardRadius,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MihuuSkeletonBox(width: 110, height: 14, radius: 6),
                    MihuuSkeletonBox(width: 82, height: 22, radius: 999),
                  ],
                ),
                SizedBox(height: 14),
                MihuuSkeletonBox(width: 220, height: 38, radius: 10),
                SizedBox(height: 18),
                MihuuSkeletonBox(height: 6, radius: 999),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: MihuuSkeletonBox(height: 36, radius: 10)),
                    SizedBox(width: 14),
                    Expanded(child: MihuuSkeletonBox(height: 36, radius: 10)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: _QuickStatSkeleton()),
              SizedBox(width: 10),
              Expanded(child: _QuickStatSkeleton()),
              SizedBox(width: 10),
              Expanded(child: _QuickStatSkeleton()),
            ],
          ),
          const SizedBox(height: 16),
          _SkeletonCardShell(
            radius: ds.cardRadius,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MihuuSkeletonBox(width: 160, height: 16, radius: 6),
                SizedBox(height: 14),
                MihuuSkeletonBox(height: 130, radius: 14),
                SizedBox(height: 12),
                MihuuSkeletonBox(height: 14, radius: 6),
                SizedBox(height: 8),
                MihuuSkeletonBox(width: 240, height: 14, radius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton rows matching imported bank statement draft items.
class MihuuImportSkeleton extends StatelessWidget {
  const MihuuImportSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return Column(
      children: [
        for (var i = 0; i < itemCount; i++) ...[
          _SkeletonCardShell(
            radius: ds.cardRadius,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: const Row(
              children: [
                MihuuSkeletonBox(width: 22, height: 22, radius: 6),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MihuuSkeletonBox(width: 150, height: 14, radius: 6),
                      SizedBox(height: 6),
                      MihuuSkeletonBox(width: 96, height: 11, radius: 6),
                    ],
                  ),
                ),
                SizedBox(width: 10),
                MihuuSkeletonBox(width: 82, height: 16, radius: 6),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _QuickStatSkeleton extends StatelessWidget {
  const _QuickStatSkeleton();

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return _SkeletonCardShell(
      radius: ds.cardRadius,
      padding: const EdgeInsets.all(12),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MihuuSkeletonBox(width: 56, height: 11, radius: 5),
          SizedBox(height: 8),
          MihuuSkeletonBox(width: 44, height: 18, radius: 6),
        ],
      ),
    );
  }
}

class _SkeletonCardShell extends StatelessWidget {
  const _SkeletonCardShell({
    required this.radius,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final double radius;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.65),
          width: ds.borderWidth,
        ),
      ),
      child: child,
    );
  }
}
