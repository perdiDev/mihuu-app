import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

Future<void> showNicknameSheet(
  BuildContext context,
  WidgetRef ref,
  String current,
) {
  final controller = TextEditingController(text: current);
  final strings = AppStrings.of(ref.read(userProfileProvider).language);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final ds = MihuuDesignSystem.of(sheetContext);
      final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Container(
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.nicknameTitle,
              style: Theme.of(sheetContext)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: controller,
              label: strings.nicknameFieldLabel,
              hint: strings.nicknameFieldHint,
            ),
            const SizedBox(height: 16),
            MihuuButton(
              label: strings.nicknameSave,
              icon: LucideIcons.check,
              expand: true,
              onPressed: () async {
                await ref
                    .read(userProfileProvider.notifier)
                    .setNickname(controller.text);
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
              },
            ),
          ],
        ),
      );
    },
  );
}
