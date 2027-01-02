import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../post_purchase/domain/regret_risk_predictor.dart';
import '../../../post_purchase/presentation/providers/regret_risk_providers.dart';
import '../../../post_purchase/presentation/widgets/regret_risk_banner.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/safe_to_spend_calculator.dart';

class DecisionHelperScreen extends ConsumerStatefulWidget {
  const DecisionHelperScreen({super.key});

  @override
  ConsumerState<DecisionHelperScreen> createState() =>
      _DecisionHelperScreenState();
}

class _DecisionHelperScreenState extends ConsumerState<DecisionHelperScreen>
    with TickerProviderStateMixin {
  int _tabIndex = 0;
  final _random = Random();

  // Coin flip state
  final _priceCtrl = TextEditingController();
  late final AnimationController _coinCtrl;
  bool? _coinResult; // true = buy, false = hold
  bool _isFlipping = false;

  // Spinning wheel state
  final List<String> _options = [
    'Ayam Geprek',
    'Es Kopi Susu',
    'Mie Ayam',
    'Masak di Rumah',
    'Nasi Goreng',
    'Seblak / Bakso',
  ];
  final _optionCtrl = TextEditingController();
  late final AnimationController _wheelCtrl;
  double _wheelAngle = 0;
  double _targetAngle = 0;
  String? _wheelResult;

  static const _wheelColors = [
    Color(0xFFF9C6D0),
    Color(0xFFA8E6CF),
    Color(0xFFFFE599),
    Color(0xFFB5D8FA),
    Color(0xFFD9C2F0),
    Color(0xFFFFC2A1),
  ];

  @override
  void initState() {
    super.initState();
    _priceCtrl.addListener(_onPriceChanged);
    _coinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _wheelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          final normalized = (_targetAngle % (2 * pi) + 2 * pi) % (2 * pi);
          final slice = (2 * pi) / _options.length;
          // Pointer is at top (-pi/2); pick slice aligned under top pointer.
          final idx = ((_options.length -
                      ((normalized + slice / 2) / slice).floor()) %
                  _options.length)
              .abs();
          setState(() {
            _wheelAngle = _targetAngle;
            _wheelResult = _options[idx % _options.length];
          });
          HapticFeedback.mediumImpact();
        }
      });
  }

  void _onPriceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _priceCtrl.removeListener(_onPriceChanged);
    _priceCtrl.dispose();
    _optionCtrl.dispose();
    _coinCtrl.dispose();
    _wheelCtrl.dispose();
    super.dispose();
  }

  void _flipCoin(int safeToSpend, RegretRiskAssessment assessment) {
    if (_isFlipping) return;
    HapticFeedback.selectionClick();
    final price =
        int.tryParse(_priceCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    // Slightly bias toward holding if Safe-to-Spend is tight or regret risk is high.
    var buyChance = safeToSpend <= 0
        ? 0.25
        : (price > 0 && price > safeToSpend)
            ? 0.35
            : 0.55;
    if (assessment.hasEnoughData && assessment.level == RegretRiskLevel.high) {
      buyChance = (buyChance - 0.10).clamp(0.15, 0.85);
    }
    final result = _random.nextDouble() < buyChance;

    setState(() {
      _isFlipping = true;
      _coinResult = null;
    });
    _coinCtrl.forward(from: 0).then((_) {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _isFlipping = false;
        _coinResult = result;
      });
    });
  }

  void _spinWheel() {
    if (_options.length < 2 || _wheelCtrl.isAnimating) return;
    HapticFeedback.lightImpact();
    setState(() => _wheelResult = null);
    final extraTurns = 4 + _random.nextInt(3);
    final randomOffset = _random.nextDouble() * 2 * pi;
    _targetAngle = _wheelAngle + extraTurns * 2 * pi + randomOffset;
    _wheelCtrl.forward(from: 0);
  }

  void _addOption() {
    final text = _optionCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _options.add(text);
      _optionCtrl.clear();
      _wheelResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final now = DateTime.now();
    final budgetAsync = ref.watch(
      analyticsBudgetSummaryProvider(year: now.year, month: now.month),
    );
    final dashAsync = ref.watch(currentMonthDashboardSummaryProvider);

    final hasBudget = budgetAsync.asData?.value.totalLimit != null &&
        budgetAsync.asData!.value.totalLimit > 0;
    final budgetRemaining = budgetAsync.asData?.value.totalRemaining ?? 0;
    final balance = dashAsync.asData?.value.balance ?? 0;
    final safeToSpend = SafeToSpendCalculator.computeDailySafeToSpend(
      budgetRemaining: budgetRemaining,
      hasBudget: hasBudget,
      monthlyBalance: balance,
      now: now,
    );

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final desiredPrice =
        int.tryParse(_priceCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final regretHistory =
        ref.watch(regretRiskHistoryProvider).asData?.value ?? const [];
    final regretAssessment = RegretRiskPredictor.assess(
      transactions: regretHistory,
      amount: desiredPrice,
      atTime: now,
    );

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: 'Mihuu Coin Flip',
            subtitle: isEn
                ? 'Torn between buying or holding? Let Mihuu help decide'
                : 'Bingung jajan atau tahan? Biar Mihuu bantu pilihin',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
              children: [
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: (safeToSpend > 0
                                  ? ds.incomeColor
                                  : ds.expenseColor)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          LucideIcons.wallet,
                          size: 20,
                          color: safeToSpend > 0
                              ? ds.incomeColor
                              : ds.expenseColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn
                                  ? 'Safe-to-Spend left today'
                                  : 'Sisa Safe-to-Spend hari ini',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(safeToSpend),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: safeToSpend > 0
                                    ? ds.incomeColor
                                    : ds.expenseColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: MihuuChip(
                        label: isEn ? 'Flip Coin' : 'Lempar Koin',
                        icon: LucideIcons.coins,
                        selected: _tabIndex == 0,
                        onTap: () => setState(() => _tabIndex = 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MihuuChip(
                        label: isEn ? 'Snack Wheel' : 'Roda Jajan',
                        icon: LucideIcons.disc3,
                        selected: _tabIndex == 1,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_tabIndex == 0) ...[
                  MihuuTextField(
                    controller: _priceCtrl,
                    label: isEn
                        ? 'Estimated snack price (optional)'
                        : 'Perkiraan harga jajanan (opsional)',
                    hint: isEn ? 'e.g. 28000' : 'Mis. 28000',
                    textCapitalization: TextCapitalization.none,
                  ),
                  const SizedBox(height: 12),
                  RegretRiskBanner(
                    assessment: regretAssessment,
                    isEn: isEn,
                    showColdStartHint: true,
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: AnimatedBuilder(
                      animation: _coinCtrl,
                      builder: (context, _) {
                        final angle = _coinCtrl.value * 6 * pi;
                        final showFace = _coinResult != null;
                        final color = !showFace
                            ? theme.colorScheme.primary
                            : (_coinResult! ? ds.incomeColor : const Color(0xFFD9822B));
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.002)
                            ..rotateY(angle),
                          child: Container(
                            width: 144,
                            height: 144,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withValues(alpha: 0.16),
                              border: Border.all(color: color, width: 4),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    !showFace
                                        ? LucideIcons.cat
                                        : (_coinResult!
                                            ? LucideIcons.shoppingBag
                                            : LucideIcons.coins),
                                    size: 38,
                                    color: color,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _isFlipping
                                        ? '...'
                                        : !showFace
                                            ? (isEn ? 'FLIP!' : 'LEMPAR!')
                                            : (_coinResult!
                                                ? (isEn ? 'BUY' : 'BELI')
                                                : (isEn ? 'HOLD' : 'TAHAN')),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_coinResult != null)
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        SafeToSpendCalculator.coinVerdict(
                          buy: _coinResult!,
                          safeToSpend: safeToSpend,
                          desiredPrice: desiredPrice,
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  MihuuButton(
                    label: _isFlipping
                        ? (isEn ? 'Flipping...' : 'Sedang berputar...')
                        : (isEn ? 'Flip Coin!' : 'Lempar Koin!'),
                    icon: LucideIcons.sparkles,
                    expand: true,
                    onPressed: _isFlipping
                        ? null
                        : () => _flipCoin(safeToSpend, regretAssessment),
                  ),
                ] else ...[
                  Center(
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: AnimatedBuilder(
                            animation: _wheelCtrl,
                            builder: (context, _) {
                              final t = Curves.easeOutCubic
                                  .transform(_wheelCtrl.value);
                              final angle = _wheelCtrl.isAnimating
                                  ? _wheelAngle +
                                      (_targetAngle - _wheelAngle) * t
                                  : _wheelAngle;
                              return Transform.rotate(
                                angle: angle,
                                child: SizedBox(
                                  width: 240,
                                  height: 240,
                                  child: CustomPaint(
                                    painter: _WheelPainter(
                                      options: _options,
                                      colors: _wheelColors,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronDown,
                          size: 32,
                          color: theme.colorScheme.onSurface,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_wheelResult != null)
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            isEn ? 'Today\'s pick:' : 'Pilihan hari ini:',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _wheelResult!,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  MihuuButton(
                    label: isEn ? 'Spin Wheel!' : 'Putar Roda!',
                    icon: LucideIcons.play,
                    expand: true,
                    onPressed: _spinWheel,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: MihuuTextField(
                          controller: _optionCtrl,
                          label: isEn ? 'Add option' : 'Tambah pilihan',
                          hint: isEn ? 'e.g. Ramen, Soup' : 'Mis. Ramen, Soto',
                        ),
                      ),
                      const SizedBox(width: 8),
                      MihuuIconButton(
                        icon: LucideIcons.plus,
                        size: 48,
                        tooltip: isEn ? 'Add' : 'Tambah',
                        onPressed: _addOption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _options.length; i++)
                        MihuuChip(
                          label: _options[i],
                          icon: _options.length > 2 ? LucideIcons.x : null,
                          selected: _wheelResult == _options[i],
                          onTap: () {
                            if (_options.length <= 2) return;
                            setState(() {
                              _options.removeAt(i);
                              _wheelResult = null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({
    required this.options,
    required this.colors,
  });

  final List<String> options;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (options.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sweep = (2 * pi) / options.length;
    final paint = Paint()..style = PaintingStyle.fill;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 2.5;

    for (var i = 0; i < options.length; i++) {
      final start = -pi / 2 - sweep / 2 + i * sweep;
      paint.color = colors[i % colors.length];
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(rect, start, sweep, true, paint);
      canvas.drawArc(rect, start, sweep, true, border);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(start + sweep / 2);
      final tp = TextPainter(
        text: TextSpan(
          text: options[i].length > 12
              ? '${options[i].substring(0, 11)}…'
              : options[i],
          style: const TextStyle(
            color: Color(0xFF2B2B2E),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: radius * 0.65);
      tp.paint(canvas, Offset(radius * 0.25, -tp.height / 2));
      canvas.restore();
    }

    canvas.drawCircle(center, 16, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) {
    if (oldDelegate.options.length != options.length) return true;
    for (var i = 0; i < options.length; i++) {
      if (oldDelegate.options[i] != options[i]) return true;
    }
    return false;
  }
}
