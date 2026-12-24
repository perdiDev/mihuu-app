import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../data/backup_repository.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  static const _intervalOptions = [1, 3, 7, 14, 30];
  static final _dateTimeFmt = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

  bool _busy = false;
  List<LocalBackupFileInfo> _localBackups = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshLocalList());
  }

  Future<void> _refreshLocalList() async {
    final customDir = ref.read(userProfileProvider).autoBackupDirectory;
    final list = await ref
        .read(backupRepositoryProvider)
        .listLocalAutoBackups(customDirectory: customDir);
    if (mounted) {
      setState(() => _localBackups = list);
    }
  }

  Future<void> _run(Future<BackupResult> Function() action) async {
    setState(() => _busy = true);
    try {
      final result = await action();
      if (mounted) showMihuuToast(context, result.message);
      await _refreshLocalList();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFolder() async {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: 'Pilih Folder Auto-Backup Mihuu',
    );
    if (uri == null || !mounted) return;
    final path = uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
    await ref
        .read(userProfileProvider.notifier)
        .setAutoBackupSettings(directory: path);
    if (!mounted) return;
    showMihuuToast(context, 'Folder backup berhasil diperbarui.');
    await _refreshLocalList();
  }

  String _intervalLabel(int days) {
    return switch (days) {
      1 => 'Harian',
      3 => 'Tiap 3 hari',
      7 => 'Mingguan',
      14 => '2 Minggu',
      30 => 'Bulanan',
      _ => 'Tiap $days hari',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(userProfileProvider);
    final now = DateTime.now();

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Backup & Restore',
            subtitle: 'Cadangkan data lokal dengan aman',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
              children: [
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.clock,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Auto-Backup Lokal Berkala',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          MihuuChip(
                            label: profile.autoBackupEnabled ? 'Aktif' : 'Mati',
                            selected: profile.autoBackupEnabled,
                            onTap: () => ref
                                .read(userProfileProvider.notifier)
                                .setAutoBackupSettings(
                                  enabled: !profile.autoBackupEnabled,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Menyimpan salinan cadangan JSON secara otomatis dengan rotasi maksimal 3 versi terakhir agar hemat penyimpanan.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (profile.autoBackupEnabled) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Jadwal backup',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _intervalOptions.map((days) {
                            return MihuuChip(
                              label: _intervalLabel(days),
                              selected: profile.autoBackupIntervalDays == days,
                              onTap: () => ref
                                  .read(userProfileProvider.notifier)
                                  .setAutoBackupSettings(intervalDays: days),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Lokasi penyimpanan',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.autoBackupDirectory ??
                              'Folder internal aplikasi (default)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: MihuuButton(
                                label: 'Pilih Folder',
                                icon: LucideIcons.folderOpen,
                                variant: MihuuButtonVariant.secondary,
                                height: 38,
                                onPressed: _busy ? null : _pickFolder,
                              ),
                            ),
                            if (profile.autoBackupDirectory != null) ...[
                              const SizedBox(width: 8),
                              MihuuButton(
                                label: 'Default',
                                variant: MihuuButtonVariant.ghost,
                                height: 38,
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        await ref
                                            .read(userProfileProvider.notifier)
                                            .setAutoBackupSettings(
                                              clearDirectory: true,
                                            );
                                        await _refreshLocalList();
                                      },
                              ),
                            ],
                          ],
                        ),
                        if (profile.lastAutoBackupAt != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Backup otomatis terakhir: ${_dateTimeFmt.format(profile.lastAutoBackupAt!.toLocal())}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        MihuuButton(
                          label: 'Buat Auto-Backup Sekarang',
                          icon: LucideIcons.refreshCw,
                          variant: MihuuButtonVariant.soft,
                          expand: true,
                          height: 40,
                          onPressed: _busy
                              ? null
                              : () => _run(() async {
                                    final res = await ref
                                        .read(backupRepositoryProvider)
                                        .performLocalAutoBackup(
                                          customDirectory:
                                              profile.autoBackupDirectory,
                                        );
                                    if (res.success) {
                                      await ref
                                          .read(userProfileProvider.notifier)
                                          .recordLastAutoBackup(DateTime.now());
                                    }
                                    return res;
                                  }),
                        ),
                        if (_localBackups.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            'Versi Tersimpan (${_localBackups.length}/3)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final item in _localBackups)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.fileJson,
                                    size: 16,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${_dateTimeFmt.format(item.modifiedAt.toLocal())} • ${(item.sizeBytes / 1024).toStringAsFixed(1)} KB',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  MihuuButton(
                                    label: 'Pulihkan',
                                    variant: MihuuButtonVariant.ghost,
                                    height: 30,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    onPressed: _busy
                                        ? null
                                        : () async {
                                            final ok =
                                                await showMihuuConfirmDialog(
                                              context,
                                              title: 'Pulihkan versi ini?',
                                              message:
                                                  'Data saat ini akan diganti dengan ${item.fileName}.',
                                            );
                                            if (!ok || !mounted) return;
                                            await _run(
                                              () => ref
                                                  .read(
                                                    backupRepositoryProvider,
                                                  )
                                                  .restoreFromLocalFile(
                                                    item.path,
                                                  ),
                                            );
                                          },
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.database,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Cadangan Manual (JSON)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Menyimpan seluruh kategori, kartu, transaksi, budget, celengan, jadwal rutin, dan template ke satu file JSON lokal.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: 'Ekspor Backup JSON',
                        icon: LucideIcons.download,
                        expand: true,
                        onPressed: _busy
                            ? null
                            : () => _run(
                                  () => ref
                                      .read(backupRepositoryProvider)
                                      .exportJsonToFile(),
                                ),
                      ),
                      const SizedBox(height: 8),
                      MihuuButton(
                        label: 'Pulihkan dari File JSON',
                        icon: LucideIcons.upload,
                        variant: MihuuButtonVariant.secondary,
                        expand: true,
                        onPressed: _busy
                            ? null
                            : () async {
                                final ok = await showMihuuConfirmDialog(
                                  context,
                                  title: 'Pulihkan data dari backup?',
                                  message:
                                      'Data saat ini akan diganti dengan isi file backup JSON yang dipilih.',
                                );
                                if (!ok || !mounted) return;
                                await _run(
                                  () => ref
                                      .read(backupRepositoryProvider)
                                      .restoreFromPickedFile(),
                                );
                              },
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
                      Row(
                        children: [
                          Icon(
                            LucideIcons.fileInput,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Impor Mutasi Bank / E-Wallet',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pindai file ekspor mutasi CSV atau PDF secara offline untuk dijadikan draf transaksi siap simpan.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      MihuuButton(
                        label: 'Buka Impor Mutasi',
                        icon: LucideIcons.upload,
                        variant: MihuuButtonVariant.soft,
                        expand: true,
                        onPressed: () => context.push('/impor-mutasi'),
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
                      Row(
                        children: [
                          Icon(
                            LucideIcons.fileSpreadsheet,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Laporan Bulanan (CSV / Excel)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ekspor transaksi bulan ${now.month}/${now.year} ke format CSV yang rapi dibuka di Excel atau Google Sheets.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: 'Ekspor CSV Bulan Ini',
                        icon: LucideIcons.fileSpreadsheet,
                        variant: MihuuButtonVariant.soft,
                        expand: true,
                        onPressed: _busy
                            ? null
                            : () => _run(
                                  () => ref
                                      .read(backupRepositoryProvider)
                                      .exportMonthlyCsvToFile(
                                        year: now.year,
                                        month: now.month,
                                      ),
                                ),
                      ),
                    ],
                  ),
                ),
                if (_busy) ...[
                  const SizedBox(height: 18),
                  const Center(child: MihuuLoader()),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
