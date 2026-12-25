import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../domain/entities/home_widget_config.dart';

class HomeWidgetLivePreview extends StatefulWidget {
  const HomeWidgetLivePreview({
    super.key,
    required this.config,
    required this.variant,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
    required this.todayExpense,
    this.showFrame = true,
  });

  final HomeWidgetConfig config;
  final HomeWidgetSizeVariant variant;
  final int balance;
  final int totalIncome;
  final int totalExpense;
  final int todayExpense;
  final bool showFrame;

  @override
  State<HomeWidgetLivePreview> createState() => _HomeWidgetLivePreviewState();
}

class _HomeWidgetLivePreviewState extends State<HomeWidgetLivePreview> {
  bool _hidden = false;
  int _counterAmount = 15000;
  String? _statusText;

  void _flashStatus(String text) {
    setState(() => _statusText = text);
  }

  MihuuMascotCharacter _toMascot(HomeWidgetCharacter char) {
    return switch (char) {
      HomeWidgetCharacter.pastelCat => MihuuMascotCharacter.pastelCat,
      HomeWidgetCharacter.moonCat => MihuuMascotCharacter.moonCat,
      HomeWidgetCharacter.strawberryCat => MihuuMascotCharacter.strawberryCat,
      HomeWidgetCharacter.bear => MihuuMascotCharacter.bear,
    };
  }

  Color _contrastingForeground(Color bg) {
    return bg.computeLuminance() > 0.56
        ? const Color(0xFF1B1E2E)
        : Colors.white;
  }

  Color _softPillForeground(Color accent, Color cardBg) {
    if ((cardBg.computeLuminance() - accent.computeLuminance()).abs() < 0.25) {
      return cardBg.computeLuminance() > 0.5
          ? const Color(0xFF2A2426)
          : const Color(0xFFF5F5F7);
    }
    return accent;
  }

  bool _isLeftCharacter(HomeWidgetCharacterPosition pos) {
    return pos == HomeWidgetCharacterPosition.topLeft ||
        pos == HomeWidgetCharacterPosition.bottomLeft;
  }

  String _actionLabel(HomeWidgetAction action) {
    return switch (action) {
      HomeWidgetAction.togglePrivacy => _hidden ? 'Intip' : 'Tutup',
      HomeWidgetAction.quickLog1 => '+ ${widget.config.quickPreset1Label}',
      HomeWidgetAction.quickLog2 => '+ ${widget.config.quickPreset2Label}',
      HomeWidgetAction.cycleMode => 'Mode',
      HomeWidgetAction.petCharacter => 'Elus',
      HomeWidgetAction.openAddTransaction => '+ Catat',
      HomeWidgetAction.openScanReceipt => 'Scan Struk',
      HomeWidgetAction.openApp => 'Buka',
    };
  }

  void _runAction(HomeWidgetAction action) {
    switch (action) {
      case HomeWidgetAction.togglePrivacy:
        setState(() => _hidden = !_hidden);
      case HomeWidgetAction.quickLog1:
        _flashStatus('Simulasi: ${widget.config.quickPreset1Label} tercatat!');
      case HomeWidgetAction.quickLog2:
        _flashStatus('Simulasi: ${widget.config.quickPreset2Label} tercatat!');
      case HomeWidgetAction.cycleMode:
        _flashStatus('Mode widget berganti');
      case HomeWidgetAction.petCharacter:
        _flashStatus('Meow! Semangat menabung!');
      case HomeWidgetAction.openAddTransaction:
        _flashStatus('Membuka form transaksi');
      case HomeWidgetAction.openScanReceipt:
        _flashStatus('Membuka pemindai struk');
      case HomeWidgetAction.openApp:
        _flashStatus('Membuka Mihuu');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    final ds = MihuuDesignSystem.of(context);
    final rawBgColor = Color(cfg.backgroundColorValue);
    final bgColor = rawBgColor.withValues(alpha: cfg.widgetOpacity);
    final textColor = Color(cfg.textColorValue);
    final mutedColor = textColor.withValues(alpha: 0.72);
    final accentColor = Color(cfg.accentColorValue);
    final primaryFg = _contrastingForeground(accentColor);
    final softPillFg = _softPillForeground(accentColor, rawBgColor);
    final softPill = accentColor.withValues(alpha: 0.16);
    final softPillBorder = accentColor.withValues(alpha: 0.30);
    final fontFamily =
        cfg.fontFamilyName.isEmpty ? null : cfg.fontFamilyName;
    final isCompact = widget.variant == HomeWidgetSizeVariant.compact;
    final isLeftChar = _isLeftCharacter(cfg.characterPosition);
    final pillRadius = (cfg.cornerRadius * 0.45).clamp(6.0, 12.0);
    final btnRadius = (cfg.cornerRadius * 0.50).clamp(8.0, 16.0);

    final titleText = switch (cfg.mode) {
      HomeWidgetMode.quickExpense => 'Catat Cepat',
      HomeWidgetMode.dailyTracker => 'Pengeluaran Hari Ini',
      HomeWidgetMode.quickCounter => 'Penghitung Nominal',
      HomeWidgetMode.balanceSummary => 'Sisa Saldo Bulan Ini',
    };

    final valueText = switch (cfg.mode) {
      HomeWidgetMode.dailyTracker =>
        _hidden ? 'Rp ••••••' : CurrencyFormatter.format(widget.todayExpense),
      HomeWidgetMode.quickCounter => CurrencyFormatter.format(_counterAmount),
      _ => _hidden ? 'Rp ••••••' : CurrencyFormatter.format(widget.balance),
    };

    final subText = _statusText ??
        switch (cfg.mode) {
          HomeWidgetMode.dailyTracker => 'Ketuk tombol untuk tambah cepat',
          HomeWidgetMode.quickExpense => 'Sekali ketuk tanpa buka app',
          HomeWidgetMode.quickCounter => 'Atur nominal lalu tekan Simpan',
          HomeWidgetMode.balanceSummary => cfg.showIncomeExpenseRow
              ? 'Masuk ${CurrencyFormatter.format(widget.totalIncome)} • Keluar ${CurrencyFormatter.format(widget.totalExpense)}'
              : '',
        };

    final cardWidth =
        isCompact ? 176.0 : (widget.showFrame ? double.infinity : 316.0);
    final cardHeight = isCompact ? 168.0 : 158.0;

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(cfg.cornerRadius),
        border: cfg.showBorder
            ? Border.all(
                color: textColor.withValues(alpha: 0.16),
                width: 1.2,
              )
            : null,
      ),
      child: Padding(
                padding: EdgeInsets.all(isCompact ? 12 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Band 1: Header
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isCompact ? 'Mihuu' : titleText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: mutedColor,
                            ),
                          ),
                        ),
                        if (isCompact && cfg.characterEnabled) ...[
                          const SizedBox(width: 4),
                          Opacity(
                            opacity: cfg.characterOpacity,
                            child: GestureDetector(
                              onTap: () => _flashStatus('Meow!'),
                              child: MihuuAnimatedMascot(
                                character: _toMascot(cfg.character),
                                pose: MihuuMascotPose.peeking,
                                size: 32,
                                animate: cfg.characterAnimated,
                                interactive: false,
                              ),
                            ),
                          ),
                        ] else if (!isCompact) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _runAction(HomeWidgetAction.cycleMode),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: softPill,
                                borderRadius: BorderRadius.circular(pillRadius),
                                border: Border.all(
                                  color: softPillBorder,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Mode',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: softPillFg,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => setState(() => _hidden = !_hidden),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: softPill,
                                borderRadius: BorderRadius.circular(pillRadius),
                                border: Border.all(
                                  color: softPillBorder,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _hidden ? 'Intip' : 'Tutup',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: softPillFg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    // Band 2: Hero balance + dedicated mascot slot (zero overlap)
                    Expanded(
                      child: Row(
                        children: [
                          if (!isCompact &&
                              cfg.characterEnabled &&
                              isLeftChar) ...[
                            Opacity(
                              opacity: cfg.characterOpacity,
                              child: GestureDetector(
                                onTap: () => _flashStatus('Meow!'),
                                child: MihuuAnimatedMascot(
                                  character: _toMascot(cfg.character),
                                  pose: MihuuMascotPose.peeking,
                                  size: 48,
                                  animate: cfg.characterAnimated,
                                  interactive: false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: isCompact
                                      ? () =>
                                          setState(() => _hidden = !_hidden)
                                      : null,
                                  child: Text(
                                    valueText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: isCompact ? 19 : 22,
                                      fontWeight: FontWeight.w800,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                if (!isCompact && subText.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    subText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 10.5,
                                      color: mutedColor,
                                    ),
                                  ),
                                ],
                                if (!isCompact &&
                                    cfg.mode ==
                                        HomeWidgetMode.dailyTracker) ...[
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: SizedBox(
                                      height: 6,
                                      width: double.infinity,
                                      child: Stack(
                                        children: [
                                          ColoredBox(
                                            color: textColor.withValues(
                                              alpha: 0.14,
                                            ),
                                            child: const SizedBox.expand(),
                                          ),
                                          FractionallySizedBox(
                                            widthFactor:
                                                (widget.todayExpense / 150000)
                                                    .clamp(0.05, 1.0),
                                            child: ColoredBox(
                                              color: accentColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!isCompact &&
                              cfg.characterEnabled &&
                              !isLeftChar) ...[
                            const SizedBox(width: 10),
                            Opacity(
                              opacity: cfg.characterOpacity,
                              child: GestureDetector(
                                onTap: () => _flashStatus('Meow!'),
                                child: MihuuAnimatedMascot(
                                  character: _toMascot(cfg.character),
                                  pose: MihuuMascotPose.peeking,
                                  size: 50,
                                  animate: cfg.characterAnimated,
                                  interactive: false,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Band 3: Action row
                    if (!isCompact &&
                        cfg.mode == HomeWidgetMode.quickCounter)
                      Row(
                        children: [
                          _MiniCounterBtn(
                            label: '-5rb',
                            bg: softPill,
                            fg: softPillFg,
                            border: softPillBorder,
                            radius: btnRadius,
                            onTap: () => setState(
                              () => _counterAmount =
                                  (_counterAmount - 5000).clamp(0, 5000000),
                            ),
                          ),
                          const SizedBox(width: 5),
                          _MiniCounterBtn(
                            label: '+5rb',
                            bg: softPill,
                            fg: softPillFg,
                            border: softPillBorder,
                            radius: btnRadius,
                            onTap: () => setState(
                              () => _counterAmount += 5000,
                            ),
                          ),
                          const SizedBox(width: 5),
                          _MiniCounterBtn(
                            label: '+10rb',
                            bg: softPill,
                            fg: softPillFg,
                            border: softPillBorder,
                            radius: btnRadius,
                            onTap: () => setState(
                              () => _counterAmount += 10000,
                            ),
                          ),
                          const SizedBox(width: 5),
                          _MiniCounterBtn(
                            label: 'Simpan',
                            bg: accentColor,
                            fg: primaryFg,
                            border: Colors.transparent,
                            radius: btnRadius,
                            onTap: () => _flashStatus(
                              'Simulasi: ${CurrencyFormatter.format(_counterAmount)}',
                            ),
                          ),
                        ],
                      )
                    else if (isCompact)
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: _PreviewButton(
                          label: _actionLabel(cfg.primaryAction),
                          bg: accentColor,
                          fg: primaryFg,
                          border: Colors.transparent,
                          radius: btnRadius,
                          fontFamily: fontFamily,
                          onTap: () => _runAction(cfg.primaryAction),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 34,
                              child: _PreviewButton(
                                label: _actionLabel(
                                  cfg.mode == HomeWidgetMode.quickExpense
                                      ? HomeWidgetAction.quickLog1
                                      : cfg.primaryAction,
                                ),
                                bg: accentColor,
                                fg: primaryFg,
                                border: Colors.transparent,
                                radius: btnRadius,
                                fontFamily: fontFamily,
                                onTap: () => _runAction(
                                  cfg.mode == HomeWidgetMode.quickExpense
                                      ? HomeWidgetAction.quickLog1
                                      : cfg.primaryAction,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 34,
                              child: _PreviewButton(
                                label: _actionLabel(
                                  cfg.mode == HomeWidgetMode.quickExpense
                                      ? HomeWidgetAction.quickLog2
                                      : cfg.secondaryAction,
                                ),
                                bg: softPill,
                                fg: softPillFg,
                                border: softPillBorder,
                                radius: btnRadius,
                                fontFamily: fontFamily,
                                onTap: () => _runAction(
                                  cfg.mode == HomeWidgetMode.quickExpense
                                      ? HomeWidgetAction.quickLog2
                                      : cfg.secondaryAction,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );

    if (!widget.showFrame) return card;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.20),
            ds.cardBorder.withValues(alpha: 0.35),
            ds.cardBackground.withValues(alpha: 0.85),
          ],
        ),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.6),
          width: ds.borderWidth,
        ),
      ),
      child: Column(
        children: [
          Center(child: card),
          const SizedBox(height: 10),
          Text(
            'Ketuk tombol atau karakter di pratinjau untuk mencoba interaksi',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _PreviewButton extends StatelessWidget {
  const _PreviewButton({
    required this.label,
    required this.bg,
    required this.fg,
    required this.border,
    required this.radius,
    required this.fontFamily,
    required this.onTap,
  });

  final String label;
  final Color bg;
  final Color fg;
  final Color border;
  final double radius;
  final String? fontFamily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: border != Colors.transparent
              ? Border.all(color: border, width: 1)
              : null,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _MiniCounterBtn extends StatelessWidget {
  const _MiniCounterBtn({
    required this.label,
    required this.bg,
    required this.fg,
    required this.border,
    required this.radius,
    required this.onTap,
  });

  final String label;
  final Color bg;
  final Color fg;
  final Color border;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            border: border != Colors.transparent
                ? Border.all(color: border, width: 1)
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
