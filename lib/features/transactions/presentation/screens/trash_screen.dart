import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';
import '../widgets/category_icon_helper.dart';

class TrashScreen extends ConsumerStatefulWidget {
  const TrashScreen({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(transactionRepositoryProvider).purgeExpiredTrash();
    });
  }

  @override
  Widget build(BuildContext context) {
    final trashAsync = ref.watch(trashTransactionsProvider);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final dateFormat = DateFormat('d MMM yyyy, HH:mm', language.localeCode);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: s.trashHeaderTitle,
            subtitle: s.trashHeaderSubtitle,
            showBack: true,
          ),
          Expanded(
            child: trashAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (error, stackTrace) => MihuuErrorState(
                message: s.trashLoadError,
                error: error,
                stackTrace: stackTrace,
                contextLabel: 'while loading trash transactions',
                onRetry: () => ref.invalidate(trashTransactionsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: MihuuSurfaceCard(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 34,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.trash2,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.trashEmptyTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.trashEmptySubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.info,
                                size: 17,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.trashCountNotice(items.length),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final tx = items[index - 1];
                    final isIncome = tx.type == TransactionKind.income;
                    final deletedAt = tx.deletedAt?.toLocal() ?? DateTime.now();
                    final daysLeft =
                        (30 - DateTime.now().difference(deletedAt).inDays)
                            .clamp(0, 30);
                    final badgeColor = tx.categoryColorHex != null
                        ? Color(tx.categoryColorHex!)
                        : (isIncome ? ds.incomeSurface : ds.expenseSurface);

                    return MihuuSurfaceCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.34),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  categoryIconFromKey(tx.categoryIconKey),
                                  size: 18,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.title,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      s.trashDeletedMeta(
                                        dateFormat.format(deletedAt),
                                        daysLeft,
                                      ),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                CurrencyFormatter.formatSigned(
                                  tx.amount,
                                  isIncome: isIncome,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isIncome
                                      ? ds.incomeColor
                                      : ds.expenseColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: MihuuButton(
                                  label: s.restore,
                                  icon: LucideIcons.rotateCcw,
                                  variant: MihuuButtonVariant.soft,
                                  height: 38,
                                  onPressed: () => _restore(tx, s),
                                ),
                              ),
                              const SizedBox(width: 8),
                              MihuuButton(
                                label: s.deletePermanently,
                                icon: LucideIcons.trash2,
                                variant: MihuuButtonVariant.secondary,
                                height: 38,
                                onPressed: () => _deletePermanently(tx, s),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _restore(TransactionEntity tx, AppStrings s) async {
    await ref.read(transactionRepositoryProvider).restoreTransaction(tx.id);
    if (mounted) {
      showMihuuToast(context, s.restoredToast(tx.title));
    }
  }

  Future<void> _deletePermanently(TransactionEntity tx, AppStrings s) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: s.deletePermanentlyTitle,
      message: s.deletePermanentlyMessage(tx.title),
    );
    if (!confirmed || !mounted) return;
    await ref
        .read(transactionRepositoryProvider)
        .permanentlyDeleteTransaction(tx.id);
    if (mounted) {
      showMihuuToast(context, s.deletedPermanentlyToast(tx.title));
    }
  }
}
