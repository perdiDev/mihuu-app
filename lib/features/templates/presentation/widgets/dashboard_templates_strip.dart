import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../providers/templates_providers.dart';

class DashboardTemplatesStrip extends ConsumerStatefulWidget {
  const DashboardTemplatesStrip({super.key});

  @override
  ConsumerState<DashboardTemplatesStrip> createState() =>
      _DashboardTemplatesStripState();
}

class _DashboardTemplatesStripState
    extends ConsumerState<DashboardTemplatesStrip> {
  int? _applyingTemplateId;

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(templatesListProvider);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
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
                    isEn ? 'Quick Log' : 'Catat Cepat',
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
                          templates.isEmpty
                              ? (isEn ? 'Create' : 'Buat')
                              : (isEn ? 'Manage' : 'Atur'),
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
                            isEn
                                ? 'Create quick buttons like Parking 2K or Coffee 20K'
                                : 'Buat tombol cepat seperti Parkir 2rb atau Kopi 20rb',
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
                      onTap: _applyingTemplateId == tpl.id
                          ? null
                          : () async {
                              setState(() => _applyingTemplateId = tpl.id);
                              try {
                                await ref
                                    .read(templatesRepositoryProvider)
                                    .applyTemplate(tpl);
                                HapticFeedback.lightImpact();
                                if (context.mounted) {
                                  final formatted =
                                      CurrencyFormatter.format(tpl.amount);
                                  showMihuuToast(
                                    context,
                                    isEn
                                        ? '"${tpl.title}" $formatted logged!'
                                        : '"${tpl.title}" $formatted dicatat!',
                                  );
                                }
                              } on Exception catch (_) {
                                if (context.mounted) {
                                  showMihuuToast(
                                    context,
                                    isEn
                                        ? 'Could not apply template. Check wallet & category.'
                                        : 'Gagal mencatat template. Periksa dompet & kategori.',
                                  );
                                }
                              } finally {
                                if (mounted) {
                                  setState(() => _applyingTemplateId = null);
                                }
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
                              '${tpl.title} • ${_compactRupiah(tpl.amount, isEn: isEn)}',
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

  String _compactRupiah(int amount, {required bool isEn}) {
    if (amount >= 1000000 && amount % 1000000 == 0) {
      return '${amount ~/ 1000000}${isEn ? 'M' : 'jt'}';
    }
    if (amount >= 1000 && amount % 1000 == 0) {
      return '${amount ~/ 1000}${isEn ? 'K' : 'rb'}';
    }
    return CurrencyFormatter.format(amount);
  }
}
