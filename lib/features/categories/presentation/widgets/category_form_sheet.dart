import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/repositories/category_repository.dart';
import '../providers/category_providers.dart';

const List<int> kCategoryColorOptions = [
  0xFFF2A7A0,
  0xFFF6C28B,
  0xFFD9A982,
  0xFFD9CC8E,
  0xFFB4D9A0,
  0xFF97C9A6,
  0xFF98D4C5,
  0xFF9AC5DB,
  0xFF8ECAE6,
  0xFF9FB4E8,
  0xFFC5B4E3,
  0xFFE5B3E0,
  0xFFD7A8C8,
  0xFFF2B6CE,
  0xFFF4A8B8,
  0xFFC9B8B0,
];

Future<void> showCategoryFormSheet(
  BuildContext context, {
  CategoryEntity? existing,
  TransactionKind initialType = TransactionKind.expense,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CategoryFormSheet(
      existing: existing,
      initialType: existing?.type ?? initialType,
    ),
  );
}

class _CategoryFormSheet extends ConsumerStatefulWidget {
  const _CategoryFormSheet({
    this.existing,
    required this.initialType,
  });

  final CategoryEntity? existing;
  final TransactionKind initialType;

  @override
  ConsumerState<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<_CategoryFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late TransactionKind _type;
  late String _iconKey;
  late int _colorHex;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.existing?.description ?? '');
    _type = widget.initialType;
    _iconKey = widget.existing?.iconKey ?? 'restaurant';
    _colorHex = widget.existing?.colorHex ?? kCategoryColorOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save(AppStrings s) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showMihuuToast(context, s.categoryFormNameRequired);
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(categoryRepositoryProvider);
      if (_isEditing) {
        await repo.updateCategory(
          id: widget.existing!.id,
          name: name,
          description: _descriptionController.text,
          type: _type,
          iconKey: _iconKey,
          colorHex: _colorHex,
        );
      } else {
        await repo.createCategory(
          name: name,
          description: _descriptionController.text,
          type: _type,
          iconKey: _iconKey,
          colorHex: _colorHex,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      showMihuuToast(
        context,
        _isEditing ? s.categoryFormUpdatedToast : s.categoryFormAddedToast,
      );
    } on CategoryFailure catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showMihuuToast(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final viewPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + viewInsets + viewPadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(_colorHex).withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Color(_colorHex).withValues(alpha: 0.6),
                    ),
                  ),
                  child: Icon(
                    categoryIconFromKey(_iconKey),
                    size: 20,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing
                            ? s.categoryFormEditTitle
                            : s.categoryFormAddTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        s.categoryFormSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  size: 34,
                  iconSize: 16,
                  tooltip: s.categoryFormCloseTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!_isEditing || !(widget.existing?.isDefault ?? false)) ...[
              Row(
                children: [
                  MihuuChip(
                    label: s.categoriesExpenseTab,
                    selected: _type == TransactionKind.expense,
                    onTap: () =>
                        setState(() => _type = TransactionKind.expense),
                  ),
                  const SizedBox(width: 8),
                  MihuuChip(
                    label: s.categoriesIncomeTab,
                    selected: _type == TransactionKind.income,
                    onTap: () => setState(() => _type = TransactionKind.income),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            MihuuTextField(
              controller: _nameController,
              label: s.categoryFormNameLabel,
              hint: s.categoryFormNameHint,
              prefixIcon: LucideIcons.tag,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _descriptionController,
              label: s.categoryFormDescLabel,
              hint: s.categoryFormDescHint,
              prefixIcon: LucideIcons.fileText,
              maxLines: 2,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            Text(
              s.categoryFormPickIcon,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in kCategoryIconOptions)
                  MihuuPressable(
                    onTap: () => setState(() => _iconKey = option.key),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _iconKey == option.key
                            ? Color(_colorHex).withValues(alpha: 0.34)
                            : theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _iconKey == option.key
                              ? theme.colorScheme.primary
                              : ds.cardBorder.withValues(alpha: 0.55),
                          width: _iconKey == option.key ? 1.6 : 1.0,
                        ),
                      ),
                      child: Icon(
                        option.icon,
                        size: 19,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              s.categoryFormPickColor,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final hex in kCategoryColorOptions)
                  MihuuPressable(
                    onTap: () => setState(() => _colorHex = hex),
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _colorHex == hex
                              ? theme.colorScheme.onSurface
                              : Colors.transparent,
                          width: 2.0,
                        ),
                      ),
                      child: _colorHex == hex
                          ? Icon(
                              LucideIcons.check,
                              size: 14,
                              color: theme.colorScheme.onSurface,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            MihuuButton(
              label: _saving
                  ? s.categoryFormSaving
                  : (_isEditing
                      ? s.categoryFormSaveEdit
                      : s.categoryFormSaveNew),
              icon: LucideIcons.check,
              expand: true,
              onPressed: _saving ? null : () => _save(s),
            ),
          ],
        ),
      ),
    );
  }
}
