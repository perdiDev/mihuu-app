import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_reminder_owl.dart';
import '../../../../core/widgets/mihuu_ui.dart';

/// Displays a full-screen blurred modal introducing a newly available
/// Weekly Report. Kuki launches smoothly up from behind the center of the
/// modal to a high apex above it, then flips in front and drops realistically
/// onto its slot with a reacting ground shadow, landing dust puffs, a subtle
/// modal impact bump, and a damped squash-and-bounce.
///
/// Returns `true` when the user taps the primary action to open the report,
/// or `false`/`null` when dismissed.
Future<bool> showWeeklyReportIntroOverlay(
  BuildContext context, {
  required MihuuMascotCharacter character,
  required bool isEn,
}) async {
  final resolvedCharacter = character == MihuuMascotCharacter.none
      ? MihuuMascotCharacter.pastelCat
      : character;

  mihuuMascotModalOpen.value = true;
  try {
    final openReport = await Navigator.of(context, rootNavigator: true).push<bool>(
      PageRouteBuilder<bool>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.36),
        barrierLabel: isEn ? 'Close weekly report notice' : 'Tutup pengingat rapor',
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (routeContext, animation, secondaryAnimation) {
          return _WeeklyReportIntroPage(
            character: resolvedCharacter,
            isEn: isEn,
            routeAnimation: animation,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(opacity: fade, child: child);
        },
      ),
    );
    return openReport ?? false;
  } finally {
    mihuuMascotModalOpen.value = false;
  }
}

class _WeeklyReportIntroPage extends StatefulWidget {
  const _WeeklyReportIntroPage({
    required this.character,
    required this.isEn,
    required this.routeAnimation,
  });

  final MihuuMascotCharacter character;
  final bool isEn;
  final Animation<double> routeAnimation;

  @override
  State<_WeeklyReportIntroPage> createState() => _WeeklyReportIntroPageState();
}

class _WeeklyReportIntroPageState extends State<_WeeklyReportIntroPage>
    with SingleTickerProviderStateMixin {
  static const double _apexProgress = 0.42;
  static const double _landProgress = 0.68;
  static const double _startY = 175.0;
  static const double _apexY = -152.0;

  late final AnimationController _jumpController;
  bool _closing = false;
  bool _didStartJump = false;

  @override
  void initState() {
    super.initState();
    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1380),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didStartJump) {
      _didStartJump = true;
      if (MediaQuery.disableAnimationsOf(context)) {
        _jumpController.value = 1.0;
      } else {
        _jumpController.forward(from: 0.0);
      }
    }
  }

  void _close({required bool openReport}) {
    if (_closing || !mounted) return;
    _closing = true;
    _jumpController.stop();
    HapticFeedback.selectionClick();
    Navigator.of(context, rootNavigator: true).pop(openReport);
  }

  @override
  void dispose() {
    _jumpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final title = widget.isEn
        ? 'Weekly Report is ready!'
        : 'Rapor Mingguan sudah siap!';
    final body = widget.isEn
        ? 'Your weekly recap and Mihuu stamp are here. Want to take a quick look?'
        : 'Rekap pengeluaran dan stempel kucing Mihuu minggu ini sudah keluar. Mau lihat sekarang?';
    final primaryLabel = widget.isEn ? 'Open Report' : 'Lihat Rapor';
    final dismissLabel = widget.isEn ? 'Later' : 'Nanti dulu';

    final owlChild = const MihuuReminderOwl(
      size: 96,
      showScroll: true,
      pose: MihuuReminderOwlPose.full,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _close(openReport: false),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: GestureDetector(
                  onTap: () {},
                  child: AnimatedBuilder(
                    animation: _jumpController,
                    builder: (context, _) {
                      final t = disableAnimations ? 1.0 : _jumpController.value;

                      // Smooth parabolic launch (easeOutQuad -> zero velocity at apex)
                      // then gravity drop (easeInQuad -> zero velocity at apex).
                      final isBehindModal = t < _apexProgress;
                      double owlY;
                      double scaleX = 1.0;
                      double scaleY = 1.0;
                      double rotation = 0.0;
                      double cardBumpY = 0.0;
                      double dustProgress = 0.0;
                      double shadowFactor = 0.0;

                      if (t < _apexProgress) {
                        final u = t / _apexProgress;
                        // Quadratic ease-out: 1 - (1 - u)^2
                        final ease = 1.0 - (1.0 - u) * (1.0 - u);
                        owlY = _startY + (_apexY - _startY) * ease;
                        final stretch = math.sin(u * math.pi);
                        final baseScale = 0.80 + 0.26 * ease;
                        scaleX = baseScale * (1.0 - 0.10 * stretch);
                        scaleY = baseScale * (1.0 + 0.13 * stretch);
                        rotation = -0.09 * stretch;
                        shadowFactor = 0.0;
                      } else if (t < _landProgress) {
                        final u = (t - _apexProgress) / (_landProgress - _apexProgress);
                        // Quadratic ease-in (gravity drop): u^2
                        final ease = u * u;
                        owlY = _apexY * (1.0 - ease);
                        final stretch = math.sin(u * math.pi);
                        final baseScale = 1.06 - 0.06 * ease;
                        scaleX = baseScale * (1.0 - 0.10 * stretch);
                        scaleY = baseScale * (1.0 + 0.14 * stretch);
                        rotation = 0.06 * stretch;
                        shadowFactor = (ease * 0.95).clamp(0.0, 1.0);
                      } else {
                        final u = (t - _landProgress) / (1.0 - _landProgress);
                        dustProgress = u;
                        // Realistic impact squash + gentle second hop + settle.
                        if (u < 0.34) {
                          final p = u / 0.34;
                          final squash = math.sin(p * math.pi);
                          owlY = 5.0 * squash;
                          scaleX = 1.0 + 0.24 * squash;
                          scaleY = 1.0 - 0.21 * squash;
                          cardBumpY = 5.0 * squash;
                          shadowFactor = 1.0 + 0.22 * squash;
                        } else if (u < 0.72) {
                          final p = (u - 0.34) / 0.38;
                          final hop = math.sin(p * math.pi);
                          owlY = -18.0 * hop;
                          scaleX = 1.0 - 0.07 * hop;
                          scaleY = 1.0 + 0.09 * hop;
                          cardBumpY = -1.6 * hop * (1.0 - p);
                          shadowFactor = 1.0 - 0.28 * hop;
                        } else {
                          final p = (u - 0.72) / 0.28;
                          final settle = math.sin(p * math.pi) * (1.0 - p * 0.5);
                          owlY = 2.0 * settle;
                          scaleX = 1.0 + 0.08 * settle;
                          scaleY = 1.0 - 0.07 * settle;
                          shadowFactor = 1.0 + 0.06 * settle;
                        }
                      }

                      // Card smoothly pops in while Kuki launches behind it.
                      final cardT = disableAnimations
                          ? 1.0
                          : ((t - 0.02) / 0.28).clamp(0.0, 1.0);
                      final cardOpacity = Curves.easeOutCubic.transform(cardT);
                      final cardScale =
                          0.90 + 0.10 * Curves.easeOutBack.transform(cardT);

                      // Copy & buttons fade in gently as Kuki nears the top.
                      final textT = disableAnimations
                          ? 1.0
                          : ((t - 0.22) / 0.30).clamp(0.0, 1.0);
                      final textOpacity = Curves.easeOutCubic.transform(textT);

                      final owlWidget = Transform.translate(
                        offset: Offset(0, owlY),
                        child: Transform.rotate(
                          angle: rotation,
                          child: Transform(
                            alignment: Alignment.bottomCenter,
                            transform: Matrix4.diagonal3Values(
                              scaleX,
                              scaleY,
                              1.0,
                            ),
                            child: owlChild,
                          ),
                        ),
                      );

                      final modalCard = Transform.translate(
                        offset: Offset(0, cardBumpY),
                        child: Opacity(
                          opacity: cardOpacity,
                          child: Transform.scale(
                            scale: cardScale,
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(maxWidth: 340),
                              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                              decoration: BoxDecoration(
                                color: ds.cardBackground,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.24),
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.16),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Reserved slot for Kuki + reacting ground shadow
                                  // and landing dust puffs.
                                  SizedBox(
                                    width: 100,
                                    height: 100,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.center,
                                      children: [
                                        if (shadowFactor > 0.01)
                                          Positioned(
                                            bottom: 3,
                                            child: IgnorePointer(
                                              child: Transform.scale(
                                                scaleX: shadowFactor.clamp(0.3, 1.25),
                                                scaleY: shadowFactor.clamp(0.3, 1.15),
                                                child: Container(
                                                  width: 66,
                                                  height: 11,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(99),
                                                    color: Colors.black.withValues(
                                                      alpha: (0.18 *
                                                              shadowFactor.clamp(
                                                                0.0,
                                                                1.1,
                                                              ))
                                                          .clamp(0.0, 0.24),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (dustProgress > 0.0 &&
                                            dustProgress < 1.0)
                                          Positioned(
                                            bottom: -8,
                                            width: 190,
                                            height: 60,
                                            child: IgnorePointer(
                                              child: CustomPaint(
                                                painter: _OwlLandingDustPainter(
                                                  progress: dustProgress,
                                                  sparkleColor:
                                                      theme.colorScheme.primary,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Opacity(
                                    opacity: textOpacity,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const SizedBox(height: 12),
                                        Text(
                                          title,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: theme.colorScheme.onSurface,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          body,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        MihuuButton(
                                          label: primaryLabel,
                                          expand: true,
                                          onPressed: () =>
                                              _close(openReport: true),
                                        ),
                                        const SizedBox(height: 8),
                                        MihuuButton(
                                          label: dismissLabel,
                                          variant: MihuuButtonVariant.ghost,
                                          expand: true,
                                          height: 42,
                                          onPressed: () =>
                                              _close(openReport: false),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );

                      // Align the owl layer right over the modal's top owl slot
                      // (22px top padding inside the card).
                      final owlPositioned = Positioned(
                        top: 22 + cardBumpY,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Center(
                            child: SizedBox(
                              width: 100,
                              height: 100,
                              child: Center(child: owlWidget),
                            ),
                          ),
                        ),
                      );

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          if (isBehindModal) owlPositioned,
                          modalCard,
                          if (!isBehindModal) owlPositioned,
                        ],
                      );
                    },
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

class _OwlLandingDustPainter extends CustomPainter {
  const _OwlLandingDustPainter({
    required this.progress,
    required this.sparkleColor,
  });

  final double progress;
  final Color sparkleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ease = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final cx = size.width * 0.5;
    final cy = size.height * 0.72;

    // Soft left/right dust puffs expanding outward from Kuki's feet.
    final dustPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65 * fade);
    for (final dir in const [-1.0, 1.0]) {
      final dx = dir * (22.0 + 46.0 * ease);
      final dy = -6.0 * math.sin(progress * math.pi);
      canvas.drawCircle(
        Offset(cx + dx, cy + dy),
        (5.5 + 5.0 * (1.0 - ease)) * fade.clamp(0.2, 1.0),
        dustPaint,
      );
      canvas.drawCircle(
        Offset(cx + dx * 0.65, cy - 8.0 * ease),
        (3.5 + 3.0 * (1.0 - ease)) * fade.clamp(0.2, 1.0),
        dustPaint,
      );
    }

    // Tiny celebratory sparkles rising on impact.
    final sparklePaint = Paint()
      ..color = sparkleColor.withValues(alpha: 0.78 * fade);
    final offsets = const [
      Offset(-44, -22),
      Offset(46, -24),
      Offset(-28, -36),
      Offset(30, -34),
    ];
    for (final base in offsets) {
      final p = Offset(
        cx + base.dx * (0.45 + 0.75 * ease),
        cy + base.dy * (0.3 + 0.9 * ease),
      );
      final r = (3.2 * (1.0 - progress * 0.7)).clamp(0.8, 3.2);
      canvas.drawCircle(p, r, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OwlLandingDustPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.sparkleColor != sparkleColor;
  }
}
