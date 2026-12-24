import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

Future<void> showLanguageSheet(
  BuildContext context,
  WidgetRef ref,
  AppLanguage current,
) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final ds = MihuuDesignSystem.of(sheetContext);
      final theme = Theme.of(sheetContext);
      final strings = AppStrings.of(current);
      return Container(
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          20 + MediaQuery.paddingOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.languageSheetTitle,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              strings.languageSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            for (final option in AppLanguage.values) ...[
              _LanguageOptionTile(
                language: option,
                selected: option == current,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  if (option == current) return;
                  await ref
                      .read(userProfileProvider.notifier)
                      .setLanguage(option);
                  if (!context.mounted) return;
                  showMihuuToast(
                    context,
                    AppStrings.of(option).languageChangedToast(option),
                  );
                },
              ),
              if (option != AppLanguage.values.last) const SizedBox(height: 8),
            ],
          ],
        ),
      );
    },
  );
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.1)
              : ds.cardBackground,
          borderRadius: BorderRadius.circular(ds.buttonRadius),
          border: Border.all(
            color: selected
                ? primary
                : ds.cardBorder.withValues(alpha: 0.8),
            width: selected ? 1.5 : ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? primary.withValues(alpha: 0.16)
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                language.shortLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                language.displayName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              Icon(
                LucideIcons.check,
                size: 18,
                color: primary,
              ),
          ],
        ),
      ),
    );
  }
}
