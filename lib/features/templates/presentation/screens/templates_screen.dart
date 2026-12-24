import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/searchable_icon_picker.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../providers/templates_providers.dart';

class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final templatesAsync = ref.watch(templatesListProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 12),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Template' : 'Tambah Template',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _TemplateFormSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Favorite Templates' : 'Template Favorit',
            subtitle: isEn
                ? 'Log routine expenses in 1 tap'
                : 'Catat pengeluaran rutin cukup 1 ketuk',
            showBack: true,
          ),
          Expanded(
            child: templatesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn ? 'Failed to load templates.' : 'Gagal memuat template.',
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              LucideIcons.zap,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isEn ? 'No templates yet' : 'Belum ada template',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Add shortcuts like Parking 2k, Coffee 20k, or Fuel 30k.'
                                : 'Tambahkan pintasan seperti Parkir 2rb, Kopi 20rb, atau Bensin 30rb.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final tpl = items[index];
                    return MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              categoryIconFromKey(tpl.iconKey),
                              size: 19,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tpl.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.format(tpl.amount),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MihuuIconButton(
                            icon: LucideIcons.trash2,
                            size: 34,
                            iconSize: 15,
                            color: ds.expenseColor,
                            onPressed: () => ref
                                .read(templatesRepositoryProvider)
                                .delete(tpl.id),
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
}

class _TemplateFormSheet extends ConsumerStatefulWidget {
  const _TemplateFormSheet();

  @override
  ConsumerState<_TemplateFormSheet> createState() => _TemplateFormSheetState();
}

class _TemplateFormSheetState extends ConsumerState<_TemplateFormSheet> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _iconKey = 'coffee';
  int? _categoryId;
  int? _cardId;
  String? _error;

  static const _iconChoicesId = [
    (key: 'coffee', label: 'Kopi'),
    (key: 'parking', label: 'Parkir'),
    (key: 'fuel', label: 'Bensin'),
    (key: 'restaurant', label: 'Makan'),
    (key: 'cookie', label: 'Jajan'),
    (key: 'shopping_bag', label: 'Belanja'),
  ];

  static const _iconChoicesEn = [
    (key: 'coffee', label: 'Coffee'),
    (key: 'parking', label: 'Parking'),
    (key: 'fuel', label: 'Fuel'),
    (key: 'restaurant', label: 'Food'),
    (key: 'cookie', label: 'Snacks'),
    (key: 'shopping_bag', label: 'Shopping'),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(bool isEn) async {
    final title = _titleCtrl.text.trim();
    final amount = int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'\D'), ''));
    if (title.isEmpty || amount == null || amount <= 0) {
      setState(
        () => _error = isEn
            ? 'Enter a title and amount greater than Rp0.'
            : 'Isi judul dan nominal lebih dari Rp0 ya.',
      );
      return;
    }
    if (_categoryId == null || _cardId == null) {
      setState(
        () => _error = isEn
            ? 'Please choose a category and card first.'
            : 'Pilih kategori dan kartu dulu ya.',
      );
      return;
    }
    await ref.read(templatesRepositoryProvider).save(
          title: title,
          amount: amount,
          type: TransactionKind.expense,
          categoryId: _categoryId!,
          cardId: _cardId!,
          iconKey: _iconKey,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final catsAsync = ref.watch(categoriesByTypeProvider(TransactionKind.expense));
    final cardsAsync = ref.watch(cardsListProvider);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEn ? 'Add 1-Tap Template' : 'Tambah Template 1 Ketuk',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _titleCtrl,
              label: isEn ? 'Shortcut name' : 'Nama pintasan',
              hint: isEn
                  ? 'e.g. Coffee, Parking, Fuel'
                  : 'Mis. Kopi, Parkir, Bensin',
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _amountCtrl,
              label: isEn ? 'Amount (Rp)' : 'Nominal (Rp)',
              hint: isEn ? 'e.g. 20000' : 'Mis. 20000',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 12),
            SearchableIconPicker(
              choices: isEn ? _iconChoicesEn : _iconChoicesId,
              selectedKey: _iconKey,
              onSelected: (key) => setState(() => _iconKey = key),
              iconBuilder: categoryIconFromKey,
            ),
            const SizedBox(height: 10),
            catsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (cats) {
                if (cats.isNotEmpty && _categoryId == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _categoryId == null) {
                      setState(() => _categoryId = cats.first.id);
                    }
                  });
                }
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: cats.map((c) {
                    return MihuuChip(
                      label: c.name,
                      selected: _categoryId == c.id,
                      onTap: () => setState(() => _categoryId = c.id),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 10),
            cardsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (cards) {
                if (cards.isNotEmpty && _cardId == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _cardId == null) {
                      setState(() => _cardId = cards.first.id);
                    }
                  });
                }
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: cards.map((card) {
                    return MihuuChip(
                      label: card.name,
                      selected: _cardId == card.id,
                      onTap: () => setState(() => _cardId = card.id),
                    );
                  }).toList(),
                );
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            MihuuButton(
              label: isEn ? 'Save Template' : 'Simpan Template',
              icon: LucideIcons.check,
              expand: true,
              onPressed: () => _save(isEn),
            ),
          ],
        ),
      ),
    );
  }
}
