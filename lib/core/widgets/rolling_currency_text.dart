import 'package:material_ui/material_ui.dart';

import '../theme/currency_formatter.dart';

/// Displays an integer IDR amount with a smooth odometer-style count transition.
/// Respects [reduceMotion] by rendering the target value immediately.
class RollingCurrencyText extends StatelessWidget {
  const RollingCurrencyText({
    super.key,
    required this.amount,
    required this.style,
    this.hidden = false,
    this.hiddenText = 'Rp ••••',
    this.reduceMotion = false,
    this.duration = const Duration(milliseconds: 420),
    this.prefix = '',
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final int amount;
  final TextStyle? style;
  final bool hidden;
  final String hiddenText;
  final bool reduceMotion;
  final Duration duration;
  final String prefix;
  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    if (hidden) {
      return Text(
        hiddenText,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    if (reduceMotion) {
      return Text(
        '$prefix${CurrencyFormatter.format(amount)}',
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final displayAmount = value.round();
        return Text(
          '$prefix${CurrencyFormatter.format(displayAmount)}',
          style: style,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// Rich variant for the hero balance number (`Rp` label smaller than digits).
class RollingBalanceRichText extends StatelessWidget {
  const RollingBalanceRichText({
    super.key,
    required this.balance,
    required this.hidden,
    required this.amountFontScale,
    required this.reduceMotion,
    this.duration = const Duration(milliseconds: 480),
  });

  final int balance;
  final bool hidden;
  final double amountFontScale;
  final bool reduceMotion;
  final Duration duration;

  Widget _buildRich(BuildContext context, int value) {
    final theme = Theme.of(context);
    final formatted = CurrencyFormatter.format(value);
    final isNegative = value < 0;
    final numericPart = formatted.replaceFirst('Rp', '').replaceFirst('-', '');

    return RichText(
      text: TextSpan(
        style: theme.textTheme.headlineLarge?.copyWith(
          fontSize: 36 * amountFontScale,
          fontWeight: FontWeight.w800,
          letterSpacing: hidden ? 1.5 : -1.4,
          color: theme.colorScheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        children: [
          if (!hidden && isNegative) const TextSpan(text: '-'),
          TextSpan(
            text: 'Rp',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: -0.2,
            ),
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: hidden ? '••••••' : numericPart.trim(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (hidden || reduceMotion) {
      return _buildRich(context, balance);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: balance.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => _buildRich(context, value.round()),
    );
  }
}
