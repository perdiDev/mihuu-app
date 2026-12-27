import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import 'dashboard_layout_tokens.dart';
import 'mihuu_cat_mascot.dart';

class DashboardHeaderSection extends ConsumerWidget {
  const DashboardHeaderSection({
    super.key,
    required this.now,
  });

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final isEn = profile.language == AppLanguage.en;
    final isZen = profile.zenModeEnabled;
    final isSettingsInNav = BottomNavConfig.normalizeIds(
      profile.bottomNavItemIds,
    ).contains(BottomNavTabId.pengaturan.name);
    final theme = Theme.of(context);

    return MihuuHeader(
      title: profile.greetingFor(now),
      subtitle: isZen
          ? (isEn ? 'Calm Mode active' : 'Mode Tenang aktif')
          : profile.subGreetingFor(now),
      titleFontSize: 18,
      subtitleFontSize: 11.5,
      padding: const EdgeInsets.fromLTRB(
        DashboardLayoutTokens.horizontalPadding,
        14,
        DashboardLayoutTokens.horizontalPadding,
        12,
      ),
      leading: const MihuuCatMascotButton(),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MihuuIconButton(
            icon: LucideIcons.layoutGrid,
            tooltip: isEn ? 'All Features & Tools' : 'Semua Fitur & Alat',
            size: 38,
            iconSize: 18,
            color: theme.colorScheme.onSurfaceVariant,
            onPressed: () => context.push('/fitur'),
          ),
          if (!isSettingsInNav) ...[
            const SizedBox(width: 6),
            MihuuIconButton(
              icon: LucideIcons.settings,
              tooltip: isEn ? 'Settings' : 'Pengaturan',
              size: 38,
              iconSize: 18,
              color: theme.colorScheme.onSurfaceVariant,
              onPressed: () {
                HapticFeedback.selectionClick();
                context.push('/pengaturan-modal');
              },
            ),
          ],
        ],
      ),
    );
  }
}
