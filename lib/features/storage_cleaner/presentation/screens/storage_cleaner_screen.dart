import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../data/storage_cleaner_service.dart';

class StorageCleanerScreen extends ConsumerStatefulWidget {
  const StorageCleanerScreen({super.key});

  @override
  ConsumerState<StorageCleanerScreen> createState() =>
      _StorageCleanerScreenState();
}

class _StorageCleanerScreenState extends ConsumerState<StorageCleanerScreen> {
  StorageUsageStats? _stats;
  bool _loading = true;
  bool _cleaning = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final stats =
          await ref.read(storageCleanerServiceProvider).inspectUsage();
      if (mounted) {
        setState(() {
          _stats = stats;
          _loading = false;
        });
      }
    } on Exception catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cleanOldPhotos() async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final stats = _stats;
    if (stats == null || stats.oldPhotoCount == 0) {
      showMihuuToast(
        context,
        isEn
            ? 'No receipt photos older than 6 months.'
            : 'Tidak ada foto struk di atas 6 bulan.',
      );
      return;
    }

    final ok = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'Delete old receipt photos?' : 'Hapus foto struk lama?',
      message: isEn
          ? '${stats.oldPhotoCount} receipt photos (${StorageCleanerService.formatBytes(stats.oldPhotosBytes)}) older than 6 months will be deleted. All transaction records stay safe.'
          : '${stats.oldPhotoCount} foto struk (${StorageCleanerService.formatBytes(stats.oldPhotosBytes)}) di atas 6 bulan akan dihapus. Semua data transaksi tetap aman.',
    );
    if (!ok || !mounted) return;

    setState(() => _cleaning = true);
    try {
      final res = await ref
          .read(storageCleanerServiceProvider)
          .deleteOldReceiptPhotos();
      if (!mounted) return;
      showMihuuToast(
        context,
        isEn
            ? '${res.deletedFiles} photos deleted, freed ${StorageCleanerService.formatBytes(res.freedBytes)}.'
            : '${res.deletedFiles} foto dihapus, hemat ${StorageCleanerService.formatBytes(res.freedBytes)}.',
      );
      await _refresh();
    } on Exception catch (_) {
      if (mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Failed to clean old photos. Please try again.'
              : 'Gagal membersihkan foto lama. Coba lagi ya.',
        );
      }
    } finally {
      if (mounted) setState(() => _cleaning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final stats = _stats;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Local Storage' : 'Penyimpanan Lokal',
            subtitle: isEn
                ? 'Keep device storage light without deleting records'
                : 'Jaga memori HP tetap lega tanpa hapus catatan',
            showBack: true,
          ),
          Expanded(
            child: _loading
                ? const Center(child: MihuuLoader())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                    children: [
                      MihuuSurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Total Mihuu Storage' : 'Total Penyimpanan Mihuu',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              StorageCleanerService.formatBytes(
                                stats?.totalBytes ?? 0,
                              ),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _StorageRow(
                              icon: LucideIcons.database,
                              label: isEn
                                  ? 'Local Database (Drift)'
                                  : 'Database Lokal (Drift)',
                              value: StorageCleanerService.formatBytes(
                                stats?.databaseBytes ?? 0,
                              ),
                              accent: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 10),
                            _StorageRow(
                              icon: LucideIcons.image,
                              label: isEn
                                  ? 'Receipt Photo Attachments (${stats?.receiptPhotoCount ?? 0} photos)'
                                  : 'Lampiran Foto Struk (${stats?.receiptPhotoCount ?? 0} foto)',
                              value: StorageCleanerService.formatBytes(
                                stats?.receiptPhotosBytes ?? 0,
                              ),
                              accent: ds.incomeColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuSurfaceCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Safe Cleanup' : 'Pembersihan Aman',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (stats?.oldPhotoCount ?? 0) > 0
                                  ? (isEn
                                      ? 'Found ${stats!.oldPhotoCount} receipt photos older than 6 months (${StorageCleanerService.formatBytes(stats.oldPhotosBytes)}).'
                                      : 'Ditemukan ${stats!.oldPhotoCount} foto struk berusia di atas 6 bulan (${StorageCleanerService.formatBytes(stats.oldPhotosBytes)}).')
                                  : (isEn
                                      ? 'All tidy! No receipt photos older than 6 months.'
                                      : 'Semua rapi! Tidak ada foto struk berusia di atas 6 bulan.'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),
                            MihuuButton(
                              label: _cleaning
                                  ? (isEn ? 'Cleaning...' : 'Membersihkan...')
                                  : (isEn
                                      ? 'Delete receipt photos > 6 months'
                                      : 'Hapus foto struk > 6 bulan'),
                              icon: LucideIcons.sparkles,
                              expand: true,
                              onPressed:
                                  (_cleaning || (stats?.oldPhotoCount ?? 0) == 0)
                                      ? null
                                      : _cleanOldPhotos,
                            ),
                          ],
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

class _StorageRow extends StatelessWidget {
  const _StorageRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: accent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
