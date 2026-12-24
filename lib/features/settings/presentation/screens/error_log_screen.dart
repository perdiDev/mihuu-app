import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/error_log_service.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

class ErrorLogScreen extends ConsumerStatefulWidget {
  const ErrorLogScreen({super.key});

  @override
  ConsumerState<ErrorLogScreen> createState() => _ErrorLogScreenState();
}

class _ErrorLogScreenState extends ConsumerState<ErrorLogScreen> {
  List<String> _entries = const [];
  bool _loading = true;
  bool _sharing = false;

  bool get _isEn =>
      ref.read(userProfileProvider).language == AppLanguage.en;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final entries = await ErrorLogService.instance.readEntries();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _shareLogs() async {
    if (_sharing || _entries.isEmpty) return;
    setState(() => _sharing = true);
    try {
      final shared = await ErrorLogService.instance.shareLogs();
      if (!mounted) return;
      if (!shared) {
        showMihuuToast(
          context,
          _isEn
              ? 'No error logs to share yet.'
              : 'Belum ada log error untuk dibagikan.',
        );
      }
    } on MissingPluginException catch (_) {
      await _copyLogs();
    } on PlatformException catch (_) {
      if (mounted) {
        showMihuuToast(
          context,
          _isEn
              ? 'Failed to open share menu. Try Copy Log instead.'
              : 'Gagal membuka menu bagikan. Coba pakai Salin Log ya.',
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _copyLogs() async {
    final text = await ErrorLogService.instance.formatForShare();
    if (text.isEmpty) {
      if (mounted) {
        showMihuuToast(
          context,
          _isEn
              ? 'No error logs to copy yet.'
              : 'Belum ada log error untuk disalin.',
        );
      }
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    showMihuuToast(
      context,
      _isEn
          ? 'Error log copied to clipboard.'
          : 'Log error disalin ke clipboard.',
    );
  }

  Future<void> _clearLogs() async {
    await ErrorLogService.instance.clear();
    if (!mounted) return;
    setState(() => _entries = const []);
    showMihuuToast(
      context,
      _isEn ? 'Error logs cleared.' : 'Log error berhasil dibersihkan.',
    );
  }

  String? _latestTimestamp() {
    if (_entries.isEmpty) return null;
    final latest = _entries.last;
    final match = RegExp(r'^\[(.+?)\]').firstMatch(latest);
    if (match == null) return null;
    final raw = match.group(1);
    if (raw == null) return null;
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return null;
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final latest = _latestTimestamp();

    return MihuuThemedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
        children: [
          MihuuHeader(
            title: isEn ? 'Error Log' : 'Log Error',
            subtitle: isEn
                ? 'Share technical logs when something goes wrong'
                : 'Bagikan catatan teknis saat ada kendala',
            showBack: true,
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 14),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_entries.isEmpty)
            MihuuSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.circleCheck,
                      size: 22,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isEn ? 'No errors recorded' : 'Tidak ada error tercatat',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isEn
                        ? 'If an issue ever happens, technical details are saved here automatically so they are easy to share.'
                        : 'Jika suatu saat terjadi kendala, detail teknisnya otomatis tersimpan di sini agar mudah dibagikan.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            MihuuSurfaceCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          LucideIcons.fileWarning,
                          color: theme.colorScheme.error,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn
                                  ? '${_entries.length} error log(s) saved'
                                  : '${_entries.length} catatan error tersimpan',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (latest != null)
                              Text(
                                isEn
                                    ? 'Last recorded: $latest'
                                    : 'Terakhir tercatat: $latest',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isEn
                        ? 'Logs only contain technical error info (no amounts or personal finance notes).'
                        : 'Log hanya berisi informasi teknis error (tanpa nominal atau catatan keuanganmu).',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  MihuuButton(
                    label: _sharing
                        ? (isEn ? 'Opening...' : 'Membuka...')
                        : (isEn ? 'Share Error Log' : 'Bagikan Log Error'),
                    icon: LucideIcons.share2,
                    expand: true,
                    onPressed: _sharing ? null : _shareLogs,
                  ),
                  const SizedBox(height: 8),
                  MihuuButton(
                    label: isEn
                        ? 'Copy Log to Clipboard'
                        : 'Salin Log ke Clipboard',
                    icon: LucideIcons.copy,
                    variant: MihuuButtonVariant.soft,
                    expand: true,
                    onPressed: _copyLogs,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            MihuuButton(
              label: isEn ? 'Clear All Error Logs' : 'Hapus Semua Log Error',
              icon: LucideIcons.trash2,
              variant: MihuuButtonVariant.soft,
              expand: true,
              onPressed: _clearLogs,
            ),
          ],
        ],
      ),
    );
  }
}
