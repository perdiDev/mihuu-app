import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/receipt_zoom_viewer.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

/// Optional offline image attachment preview and picker trigger.
class TransactionImagePickerField extends ConsumerWidget {
  const TransactionImagePickerField({
    super.key,
    required this.imagePath,
    required this.isPicking,
    required this.onPick,
    required this.onRemove,
  });

  final String? imagePath;
  final bool isPicking;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);
    final hasImage = imagePath != null && imagePath!.isNotEmpty;

    if (!hasImage) {
      return MihuuPressable(
        onTap: isPicking ? null : onPick,
        pressedScale: 0.985,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isPicking ? LucideIcons.clock : LucideIcons.imagePlus,
                  size: 17,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isPicking ? s.imgPickerOpening : s.imgPickerAdd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final file = File(imagePath!);
    final heroTag = 'form-receipt-${imagePath!}';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ds.cardBackground.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: ds.cardBorder.withValues(alpha: 0.68)),
      ),
      child: Row(
        children: [
          MihuuPressable(
            onTap: () => showReceiptZoomViewer(
              context,
              imagePath: imagePath!,
              heroTag: heroTag,
              title: s.imgPickerReceiptTitle,
            ),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular((radius * 0.7).clamp(8.0, 12.0)),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Hero(
                  tag: heroTag,
                  child: Image.file(
                    file,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        LucideIcons.image,
                        color: theme.colorScheme.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.imgPickerAttached,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.imgPickerOffline,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          MihuuIconButton(
            onPressed: isPicking ? null : onPick,
            tooltip: s.imgPickerReplace,
            icon: LucideIcons.pencil,
            size: 36,
            iconSize: 18,
            bordered: false,
            backgroundColor: Colors.transparent,
          ),
          MihuuIconButton(
            onPressed: onRemove,
            tooltip: s.imgPickerRemove,
            icon: LucideIcons.trash2,
            size: 36,
            iconSize: 18,
            color: theme.colorScheme.error,
            bordered: false,
            backgroundColor: Colors.transparent,
          ),
        ],
      ),
    );
  }
}
