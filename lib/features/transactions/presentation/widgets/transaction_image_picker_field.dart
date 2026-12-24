import 'dart:io';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/receipt_zoom_viewer.dart';

/// Optional offline image attachment preview and picker trigger.
class TransactionImagePickerField extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.cardRadius * 0.72).clamp(12.0, 18.0);
    final hasImage = imagePath != null && imagePath!.isNotEmpty;

    if (!hasImage) {
      return MihuuButton(
        label: isPicking
            ? 'Membuka foto...'
            : 'Tambah gambar / struk (opsional)',
        icon: isPicking
            ? LucideIcons.clock
            : LucideIcons.image,
        variant: MihuuButtonVariant.secondary,
        alignment: Alignment.centerLeft,
        expand: true,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        onPressed: isPicking ? null : onPick,
      );
    }

    final file = File(imagePath!);
    final heroTag = 'form-receipt-${imagePath!}';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: ds.cardBorder.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          MihuuPressable(
            onTap: () => showReceiptZoomViewer(
              context,
              imagePath: imagePath!,
              heroTag: heroTag,
              title: 'Foto Struk',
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
                  'Gambar terlampir',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tersimpan offline di perangkat',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          MihuuIconButton(
            onPressed: isPicking ? null : onPick,
            tooltip: 'Ganti gambar',
            icon: LucideIcons.pencil,
            size: 36,
            iconSize: 18,
            bordered: false,
            backgroundColor: Colors.transparent,
          ),
          MihuuIconButton(
            onPressed: onRemove,
            tooltip: 'Hapus gambar',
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
