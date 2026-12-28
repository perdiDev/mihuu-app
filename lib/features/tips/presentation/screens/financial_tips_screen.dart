import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/financial_tip.dart';
import '../../domain/entities/financial_tips_en.dart';

class FinancialTipsScreen extends ConsumerStatefulWidget {
  const FinancialTipsScreen({super.key});

  @override
  ConsumerState<FinancialTipsScreen> createState() =>
      _FinancialTipsScreenState();
}

class _FinancialTipsScreenState extends ConsumerState<FinancialTipsScreen> {
  final _pageController = PageController(viewportFraction: 0.9);
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 24;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? '1-Min Tips' : 'Tips 1 Menit',
            subtitle: isEn
                ? 'Casual offline reads by Mihuu the cat'
                : 'Bacaan santai offline ala kucing Mihuu',
            showBack: true,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: offlineFinancialTips.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final tip = localizedFinancialTip(
                  offlineFinancialTips[index],
                  isEn: isEn,
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 20,
                  ),
                  child: MihuuSurfaceCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tip.category,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${index + 1}/${offlineFinancialTips.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.22),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            _iconForTipCategory(
                              offlineFinancialTips[index].category,
                            ),
                            size: 26,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tip.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tip.body,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: ds.incomeSurface.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '"${tip.catQuote.trim()}"',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, bottomPadding),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 6,
                      child: Stack(
                        children: [
                          Container(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.12),
                          ),
                          FractionallySizedBox(
                            widthFactor: (_currentIndex + 1) /
                                offlineFinancialTips.length,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_currentIndex + 1} / ${offlineFinancialTips.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

IconData _iconForTipCategory(String category) {
  switch (category) {
    case 'Anti Impulsif':
      return LucideIcons.shieldCheck;
    case 'Atur Gaji':
      return LucideIcons.wallet;
    case 'Belanja':
      return LucideIcons.shoppingBag;
    case 'Catatan Pintar':
      return LucideIcons.notebookPen;
    case 'Dana Darurat':
      return LucideIcons.umbrella;
    case 'Digital':
      return LucideIcons.smartphone;
    case 'Evaluasi':
      return LucideIcons.chartColumn;
    case 'Hiburan':
      return LucideIcons.sparkles;
    case 'Kebiasaan':
      return LucideIcons.repeat;
    case 'Makan':
      return LucideIcons.utensils;
    case 'Perspektif':
      return LucideIcons.compass;
    case 'Tabungan':
      return LucideIcons.piggyBank;
    case 'Transport':
      return LucideIcons.bus;
    case 'Tujuan Keuangan':
      return LucideIcons.target;
    default:
      return LucideIcons.lightbulb;
  }
}
