import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/regret_risk_predictor.dart';

class RegretRiskBanner extends StatelessWidget {
  const RegretRiskBanner({
    super.key,
    required this.assessment,
    required this.isEn,
    this.showColdStartHint = false,
  });

  final RegretRiskAssessment assessment;
  final bool isEn;
  final bool showColdStartHint;

  @override
  Widget build(BuildContext context) {
    if (!assessment.hasEnoughData && !showColdStartHint) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    if (!assessment.hasEnoughData) {
      return MihuuSurfaceCard(
        padding: const EdgeInsets.all(12),
        backgroundColor: ds.cardBackground,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              LucideIcons.sparkles,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isEn ? assessment.summaryEn : assessment.summaryId,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final (accent, surface, badgeLabel, icon) = switch (assessment.level) {
      RegretRiskLevel.high => (
          ds.expenseColor,
          ds.expenseSurface,
          isEn ? 'High Regret Risk' : 'Risiko Nyesel Tinggi',
          LucideIcons.shieldAlert,
        ),
      RegretRiskLevel.medium => (
          const Color(0xFFD9822B),
          const Color(0xFFD9822B).withValues(alpha: 0.12),
          isEn ? 'Medium Regret Risk' : 'Risiko Nyesel Sedang',
          LucideIcons.triangleAlert,
        ),
      RegretRiskLevel.low => (
          ds.incomeColor,
          ds.incomeSurface,
          isEn ? 'Low Regret Risk' : 'Risiko Nyesel Rendah',
          LucideIcons.sparkles,
        ),
    };

    final factors = isEn ? assessment.riskFactorsEn : assessment.riskFactorsId;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(12),
      backgroundColor: surface,
      borderColor: accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isEn
                      ? 'Worth-It Score ${assessment.worthItScorePercent}%'
                      : 'Skor Worth-It ${assessment.worthItScorePercent}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isEn ? assessment.summaryEn : assessment.summaryId,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (factors.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final factor in factors)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: ds.cardBackground.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      factor,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
