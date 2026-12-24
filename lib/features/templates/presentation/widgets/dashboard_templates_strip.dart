import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../providers/templates_providers.dart';

class DashboardTemplatesStrip extends ConsumerWidget {
  const DashboardTemplatesStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(templatesListProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return templatesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (templates) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'Catat Cepat (1 Ketuk)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const Spacer(),
                  MihuuPressable(
                    onTap: () => context.push('/template'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          templates.isEmpty ? 'Buat' : 'Atur',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 15,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (templates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MihuuPressable(
                  onTap: () => context.push('/template'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: ds.cardBackground.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ds.cardBorder.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.zap,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Buat tombol cepat seperti Parkir 2rb atau Kopi 20rb',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: templates.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final tpl = templates[index];
                    return MihuuPressable(
                      onTap: () async {
                        await ref
                            .read(templatesRepositoryProvider)
                            .applyTemplate(tpl);
                        HapticFeedback.lightImpact();
                        if (context.mounted) {
                          showMihuuToast(
                            context,
                            '"${tpl.title}" ${CurrencyFormatter.format(tpl.amount)} dicatat!',
                          );
                        }
                      },
                      pressedScale: 0.94,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: ds.cardBackground,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: ds.cardBorder.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              categoryIconFromKey(tpl.iconKey),
                              size: 15,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${tpl.title} • ${_compactRupiah(tpl.amount)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  String _compactRupiah(int amount) {
    if (amount >= 1000000 && amount % 1000000 == 0) {
      return '${amount ~/ 1000000}jt';
    }
    if (amount >= 1000 && amount % 1000 == 0) {
      return '${amount ~/ 1000}rb';
    }
    return CurrencyFormatter.format(amount);
  }
}
