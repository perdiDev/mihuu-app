import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/device_integration_service.dart';
import '../mihuu_design_system.dart';
import 'mihuu_decoration_painter.dart';
import 'mihuu_surface_card.dart';

class MihuuBalanceFrame extends ConsumerStatefulWidget {
  const MihuuBalanceFrame({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.padding = const EdgeInsets.all(20),
    this.enableTiltSheen = true,
    this.reduceMotion = false,
    this.accentTint,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final bool enableTiltSheen;
  final bool reduceMotion;
  final Color? accentTint;

  @override
  ConsumerState<MihuuBalanceFrame> createState() => _MihuuBalanceFrameState();
}

class _MihuuBalanceFrameState extends ConsumerState<MihuuBalanceFrame> {
  static const _deviceService = DeviceIntegrationService();
  StreamSubscription<Offset>? _tiltSub;
  Offset _tilt = Offset.zero;
  bool _powerSave = false;
  int _syncGeneration = 0;

  @override
  void initState() {
    super.initState();
    _syncTiltSubscription();
  }

  @override
  void didUpdateWidget(covariant MihuuBalanceFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduceMotion != widget.reduceMotion ||
        oldWidget.enableTiltSheen != widget.enableTiltSheen) {
      _syncTiltSubscription();
    }
  }

  Future<void> _syncTiltSubscription() async {
    final generation = ++_syncGeneration;
    await _tiltSub?.cancel();
    _tiltSub = null;
    if (generation != _syncGeneration) return;
    if (!widget.enableTiltSheen || widget.reduceMotion) {
      if (mounted && _tilt != Offset.zero) {
        setState(() => _tilt = Offset.zero);
      }
      return;
    }
    final isPowerSave = await _deviceService.isPowerSaveMode();
    if (!mounted || generation != _syncGeneration) return;
    _powerSave = isPowerSave;
    if (isPowerSave) {
      if (_tilt != Offset.zero) setState(() => _tilt = Offset.zero);
      return;
    }
    _tiltSub = _deviceService.tiltStream.listen((offset) {
      if (!mounted) return;
      setState(() => _tilt = offset);
    });
  }

  @override
  void dispose() {
    _syncGeneration++;
    _tiltSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final hasTopEarSpace = ds.heroDecoration == MihuuHeroDecoration.catEars ||
        ds.heroDecoration == MihuuHeroDecoration.bearEars;
    final hasDecoration = ds.heroDecoration != MihuuHeroDecoration.none;
    final showSheen =
        widget.enableTiltSheen && !widget.reduceMotion && !_powerSave;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = widget.accentTint;
    final gradient = tint != null
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(ds.heroGradientStart, tint, isDark ? 0.24 : 0.14)!,
              Color.lerp(ds.heroGradientEnd, tint, isDark ? 0.34 : 0.22)!,
            ],
          )
        : (ds.heroGradientStart == ds.heroGradientEnd
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ds.heroGradientStart, ds.heroGradientEnd],
              ));

    final cardContent = MihuuSurfaceCard(
      padding: widget.padding,
      gradient: gradient,
      child: widget.child,
    );

    return Padding(
      padding: widget.margin,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: hasTopEarSpace ? 14 : (hasDecoration ? 6 : 0),
            ),
            child: showSheen
                ? Stack(
                    children: [
                      cardContent,
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(ds.cardRadius),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 90),
                              curve: Curves.easeOut,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment(
                                    -0.9 + (_tilt.dx * 0.7),
                                    -1.0 + (_tilt.dy * 0.5),
                                  ),
                                  end: Alignment(
                                    0.9 + (_tilt.dx * 0.7),
                                    1.0 + (_tilt.dy * 0.5),
                                  ),
                                  colors: [
                                    Colors.white.withValues(alpha: 0.0),
                                    Colors.white.withValues(
                                      alpha:
                                          Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? 0.06
                                              : 0.16,
                                    ),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                  stops: const [0.3, 0.5, 0.7],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : cardContent,
          ),
          if (hasDecoration)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: hasTopEarSpace ? 26 : 24,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: MihuuHeroDecorationPainter(
                    decoration: ds.heroDecoration,
                    primaryColor: ds.decorationPrimary,
                    accentColor: ds.decorationAccent,
                    borderColor: ds.cardBorder,
                    borderWidth: ds.borderWidth,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
