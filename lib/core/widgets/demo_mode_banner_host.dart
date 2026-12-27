import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../database/demo_mode_provider.dart';
import '../router/app_router.dart';
import 'mihuu_ui.dart';

/// Shows a confirmation modal before entering Mode Pamer.
Future<bool> confirmEnterDemoMode(
  BuildContext context,
  WidgetRef ref, {
  required bool isEnglish,
}) async {
  final confirmed = await showMihuuConfirmDialog(
    context,
    title: isEnglish ? 'Enter Showcase Mode?' : 'Masuk ke Mode Pamer?',
    message: isEnglish
        ? 'Mihuu will open safe temporary sample data anchored to today. Your real records stay untouched, and anything you add in Showcase Mode resets when you exit.'
        : 'Mihuu akan membuka data contoh sementara yang selalu mengikuti hari ini. Catatan aslimu tetap utuh, dan semua input di Mode Pamer akan hilang saat kamu keluar.',
    cancelLabel: isEnglish ? 'Cancel' : 'Batal',
    confirmLabel: isEnglish ? 'Enter' : 'Masuk',
    destructive: false,
  );
  if (!confirmed) return false;
  clearActiveMihuuToast();
  ref.read(demoModeProvider.notifier).setEnabled(true);
  return true;
}

/// Shows a confirmation modal before exiting Mode Pamer and clears any
/// lingering toast from the sandbox session.
Future<bool> confirmExitDemoMode(
  BuildContext context,
  WidgetRef ref, {
  required bool isEnglish,
}) async {
  final confirmed = await showMihuuConfirmDialog(
    context,
    title: isEnglish ? 'Exit Showcase Mode?' : 'Keluar dari Mode Pamer?',
    message: isEnglish
        ? 'Any data you added or changed in Showcase Mode will be discarded and not saved. You will return to your real records.'
        : 'Data yang sudah kamu tambahkan atau ubah selama di Mode Pamer akan dihapus dan tidak tersimpan. Kamu akan kembali ke catatan aslimu.',
    cancelLabel: isEnglish ? 'Cancel' : 'Batal',
    confirmLabel: isEnglish ? 'Exit' : 'Keluar',
    destructive: true,
  );
  if (!confirmed) return false;
  clearActiveMihuuToast();
  ref.read(demoModeProvider.notifier).setEnabled(false);
  return true;
}

/// Wraps the app router output with a persistent top banner whenever
/// Mode Pamer ([demoModeProvider]) is active so users always know they are
/// interacting with disposable sandbox data.
class DemoModeBannerHost extends ConsumerWidget {
  const DemoModeBannerHost({
    super.key,
    required this.child,
    required this.isEnglish,
  });

  final Widget child;
  final bool isEnglish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoMode = ref.watch(demoModeProvider);
    if (!demoMode) return child;

    return Column(
      children: [
        _GlobalDemoModeBanner(isEnglish: isEnglish),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}

class _GlobalDemoModeBanner extends ConsumerWidget {
  const _GlobalDemoModeBanner({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bannerBg = colors.primaryContainer;
    final bannerFg = colors.onPrimaryContainer;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bannerBg,
        border: Border(
          bottom: BorderSide(
            color: colors.primary.withValues(alpha: 0.25),
            width: 0.75,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            children: [
              Icon(
                LucideIcons.flaskConical,
                size: 14,
                color: bannerFg,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isEnglish
                      ? 'Showcase Mode — data resets when you exit'
                      : 'Mode Pamer aktif — input hilang saat keluar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: bannerFg,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              MihuuPressable(
                onTap: () {
                  final dialogContext =
                      rootNavigatorKey.currentContext ?? context;
                  confirmExitDemoMode(
                    dialogContext,
                    ref,
                    isEnglish: isEnglish,
                  );
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      isEnglish ? 'Exit' : 'Keluar',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
