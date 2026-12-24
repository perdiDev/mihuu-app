import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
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
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final uri = await FilePicker.pickDirectory(
      dialogTitle: s.backupPickFolderTitle,
    );
    if (uri == null || !mounted) return;
    final path = uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
    await ref
        .read(userProfileProvider.notifier)
        .setAutoBackupSettings(directory: path);
    if (!mounted) return;
    showMihuuToast(context, s.backupFolderUpdatedToast);
    await _refreshLocalList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final dateTimeFmt =
        DateFormat('d MMM yyyy, HH:mm', profile.language.localeCode);
    final now = DateTime.now();

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: s.backupTitle,
            subtitle: s.backupSubtitle,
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
                              s.backupAutoTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          MihuuChip(
                            label: profile.autoBackupEnabled
                                ? s.backupActive
                                : s.backupOff,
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
                        s.backupAutoDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (profile.autoBackupEnabled) ...[
                        const SizedBox(height: 12),
                        Text(
                          s.backupScheduleLabel,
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
                              label: s.backupIntervalLabel(days),
                              selected: profile.autoBackupIntervalDays == days,
                              onTap: () => ref
                                  .read(userProfileProvider.notifier)
                                  .setAutoBackupSettings(intervalDays: days),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.backupLocationLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.autoBackupDirectory ??
                              s.backupDefaultLocation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: MihuuButton(
                                label: s.backupPickFolderButton,
                                icon: LucideIcons.folderOpen,
                                variant: MihuuButtonVariant.secondary,
                                height: 38,
                                onPressed: _busy ? null : _pickFolder,
                              ),
                            ),
                            if (profile.autoBackupDirectory != null) ...[
                              const SizedBox(width: 8),
                              MihuuButton(
                                label: s.backupDefaultButton,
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
                            s.backupLastAutoLabel(
                              dateTimeFmt.format(
                                profile.lastAutoBackupAt!.toLocal(),
                              ),
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        MihuuButton(
                          label: s.backupRunAutoNow,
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
                            s.backupSavedVersions(_localBackups.length),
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
                                      '${dateTimeFmt.format(item.modifiedAt.toLocal())} • ${(item.sizeBytes / 1024).toStringAsFixed(1)} KB',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  MihuuButton(
                                    label: s.backupRestoreButton,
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
                                              title:
                                                  s.backupRestoreVersionTitle,
                                              message:
                                                  s.backupRestoreVersionMessage(
                                                item.fileName,
                                              ),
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
                            s.backupManualTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.backupManualDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: s.backupExportJsonButton,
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
                        label: s.backupRestoreFileButton,
                        icon: LucideIcons.upload,
                        variant: MihuuButtonVariant.secondary,
                        expand: true,
                        onPressed: _busy
                            ? null
                            : () async {
                                final ok = await showMihuuConfirmDialog(
                                  context,
                                  title: s.backupRestoreConfirmTitle,
                                  message: s.backupRestoreConfirmMessage,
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
                            s.backupImportTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.backupImportDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      MihuuButton(
                        label: s.backupOpenImportButton,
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
                            s.backupCsvTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.backupCsvDesc(now.month, now.year),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: s.backupExportCsvButton,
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
