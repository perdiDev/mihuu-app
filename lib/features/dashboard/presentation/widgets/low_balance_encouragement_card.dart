import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/low_balance_encouragement.dart';

class LowBalanceEncouragementCard extends StatelessWidget {
  const LowBalanceEncouragementCard({
    super.key,
    required this.balance,
    required this.threshold,
    required this.paydayDay,
    required this.enabled,
  });

  final int balance;
  final int threshold;
  final int paydayDay;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (!enabled ||
        !LowBalanceEncouragement.shouldShow(
          balance: balance,
          now: now,
          threshold: threshold,
          paydayDay: paydayDay,
        )) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final daysLeft = LowBalanceEncouragement.daysUntilPayday(
      now: now,
      paydayDay: paydayDay,
    );

    return MihuuSurfaceCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.heart,
              size: 16,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LowBalanceEncouragement.messageFor(now),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Kurang lebih $daysLeft hari lagi menuju tanggal gajian ($paydayDay).',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
