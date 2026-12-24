import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';
import 'mihuu_ui.dart';

/// Displays explicit step-by-step progress feedback (e.g.,
/// "Membaca gambar → Mengenali harga → Memeriksa total") instead of a generic
/// spinner during 1–3 second offline operations.
class MihuuStepProgressCard extends StatelessWidget {
  const MihuuStepProgressCard({
    super.key,
    required this.title,
    required this.steps,
    required this.activeStepIndex,
  });

  final String title;
  final List<String> steps;
  final int activeStepIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: BorderRadius.circular(ds.cardRadius),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.72),
          width: ds.borderWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const MihuuLoader(size: 18, strokeWidth: 2.2),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++) ...[
            _StepRow(
              label: steps[i],
              isDone: i < activeStepIndex,
              isActive: i == activeStepIndex,
            ),
            if (i < steps.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.isDone,
    required this.isActive,
  });

  final String label;
  final bool isDone;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final color = isDone
        ? ds.incomeColor
        : (isActive
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45));

    return AnimatedOpacity(
      opacity: isDone || isActive ? 1.0 : 0.55,
      duration: const Duration(milliseconds: 220),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: isDone || isActive
                  ? color.withValues(alpha: 0.16)
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
            child: Center(
              child: isDone
                  ? Icon(LucideIcons.check, size: 13, color: color)
                  : (isActive
                      ? Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isDone || isActive
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a modal step-progress dialog driven by [stepNotifier].
Future<void> showMihuuStepProgressDialog(
  BuildContext context, {
  required String title,
  required List<String> steps,
  required ValueNotifier<int> stepNotifier,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, _) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Material(
            color: Colors.transparent,
            child: ValueListenableBuilder<int>(
              valueListenable: stepNotifier,
              builder: (_, activeIndex, _) => MihuuStepProgressCard(
                title: title,
                steps: steps,
                activeStepIndex: activeIndex,
              ),
            ),
          ),
        ),
      );
    },
  );
}
