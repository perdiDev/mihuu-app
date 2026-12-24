import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

enum _CheckStatus { ok, warn, info }

class NotificationHealthScreen extends ConsumerStatefulWidget {
  const NotificationHealthScreen({super.key});

  @override
  ConsumerState<NotificationHealthScreen> createState() =>
      _NotificationHealthScreenState();
}

class _NotificationHealthScreenState
    extends ConsumerState<NotificationHealthScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _checking = true;
  bool _sendingTest = false;
  bool? _notificationsEnabled;
  bool? _exactAlarmsAllowed;
  bool _biometricSupported = false;

  @override
  void initState() {
    super.initState();
    _runChecks();
  }

  Future<void> _runChecks() async {
    setState(() => _checking = true);
    final notif = ref.read(notificationServiceProvider);

    final notifEnabled = await notif.areNotificationsEnabled();
    final exactAlarms = await notif.canScheduleExactAlarms();
    var bioOk = false;
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      bioOk = supported && canCheck;
    } on PlatformException catch (_) {
      bioOk = false;
    } on Exception catch (_) {
      bioOk = false;
    }

    if (!mounted) return;
    setState(() {
      _notificationsEnabled = notifEnabled;
      _exactAlarmsAllowed = exactAlarms;
      _biometricSupported = bioOk;
      _checking = false;
    });
  }

  Future<void> _sendTestNotification() async {
    setState(() => _sendingTest = true);
    try {
      final nickname = ref.read(userProfileProvider).nickname;
      final notif = ref.read(notificationServiceProvider);
      if (_notificationsEnabled == false) {
        final granted = await notif.requestNotificationsPermission();
        if (granted != null && mounted) {
          setState(() => _notificationsEnabled = granted);
        }
      }
      await notif.showTestNotification(nickname: nickname);
      HapticFeedback.lightImpact();
      if (!mounted) return;
      showMihuuToast(
        context,
        'Notifikasi tes dikirim! Cek panel notifikasi HP-mu ya.',
      );
    } finally {
      if (mounted) setState(() => _sendingTest = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isAndroid = Platform.isAndroid;

    final notifStatus = switch (_notificationsEnabled) {
      true => _CheckStatus.ok,
      false => _CheckStatus.warn,
      null => _CheckStatus.info,
    };
    final notifDetail = switch (_notificationsEnabled) {
      true => 'Aktif — pengingat harian Mihuu boleh muncul.',
      false => 'Diblokir oleh sistem. Ketuk Minta Izin untuk mengaktifkan.',
      null => 'Status izin belum terbaca di perangkat ini.',
    };

    final batteryStatus = switch (_exactAlarmsAllowed) {
      true => _CheckStatus.ok,
      false => _CheckStatus.warn,
      null => _CheckStatus.info,
    };
    final batteryDetail = isAndroid
        ? (_exactAlarmsAllowed == true
            ? 'Jadwal alarm tepat waktu diizinkan. Pastikan Mihuu tidak dibatasi di Penghemat Baterai.'
            : 'Aktifkan izin Alarm & Pengingat serta atur baterai Mihuu ke "Tanpa Pembatasan" di Pengaturan HP.')
        : 'Di perangkat ini, pengingat mengikuti pengaturan Background App Refresh sistem.';

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: 'Cek Izin & Notifikasi',
            subtitle: 'Pastikan pengingat lucu Mihuu nggak diblokir HP',
            showBack: true,
            trailing: MihuuIconButton(
              icon: LucideIcons.refreshCw,
              tooltip: 'Cek ulang',
              size: 40,
              iconSize: 18,
              onPressed: _checking ? null : _runChecks,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
              children: [
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              LucideIcons.bellRing,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Uji Pengingat Langsung',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Kirim 1 notifikasi lucu sekarang untuk memastikan muncul.',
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
                      MihuuButton(
                        label: _sendingTest
                            ? 'Mengirim...'
                            : 'Kirim Notifikasi Tes Sekarang',
                        icon: LucideIcons.send,
                        expand: true,
                        onPressed: _sendingTest ? null : _sendTestNotification,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Status Izin Perangkat',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                if (_checking)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: MihuuLoader(size: 24)),
                  )
                else ...[
                  _HealthItemCard(
                    icon: LucideIcons.bell,
                    title: 'Notifikasi',
                    subtitle: notifDetail,
                    status: notifStatus,
                    badgeLabel: switch (notifStatus) {
                      _CheckStatus.ok => 'Aman',
                      _CheckStatus.warn => 'Perlu Izin',
                      _CheckStatus.info => 'Cek Manual',
                    },
                    actionLabel: _notificationsEnabled == false
                        ? 'Minta Izin'
                        : null,
                    onAction: _notificationsEnabled == false
                        ? () async {
                            final granted = await ref
                                .read(notificationServiceProvider)
                                .requestNotificationsPermission();
                            if (!mounted) return;
                            setState(() => _notificationsEnabled = granted);
                          }
                        : null,
                  ),
                  const SizedBox(height: 10),
                  _HealthItemCard(
                    icon: LucideIcons.camera,
                    title: 'Kamera (Scan Struk)',
                    subtitle:
                        'Izin kamera diminta otomatis saat pertama kali membuka Scan Struk offline.',
                    status: _CheckStatus.info,
                    badgeLabel: 'Saat dipakai',
                  ),
                  const SizedBox(height: 10),
                  _HealthItemCard(
                    icon: LucideIcons.fingerprintPattern,
                    title: 'Biometrik (Sidik Jari / Wajah)',
                    subtitle: _biometricSupported
                        ? 'Perangkat mendukung kunci biometrik untuk mengamankan saldo Mihuu.'
                        : 'Biometrik belum tersedia atau belum diatur di perangkat ini.',
                    status:
                        _biometricSupported ? _CheckStatus.ok : _CheckStatus.info,
                    badgeLabel: _biometricSupported ? 'Siap' : 'Opsional',
                  ),
                  const SizedBox(height: 10),
                  _HealthItemCard(
                    icon: LucideIcons.batteryCharging,
                    title: 'Penghemat Baterai Android',
                    subtitle: batteryDetail,
                    status: batteryStatus,
                    badgeLabel: switch (batteryStatus) {
                      _CheckStatus.ok => 'Lancar',
                      _CheckStatus.warn => 'Cek Pengaturan',
                      _CheckStatus.info => 'Info',
                    },
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(ds.cardRadius * 0.8),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    'Tips: Di HP Xiaomi, Oppo, Vivo, atau Samsung, buka Info Aplikasi → Mihuu → Baterai → pilih "Tidak dibatasi" agar pengingat malam tidak tertunda.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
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

class _HealthItemCard extends StatelessWidget {
  const _HealthItemCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.badgeLabel,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final _CheckStatus status;
  final String badgeLabel;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final statusColor = switch (status) {
      _CheckStatus.ok => ds.incomeColor,
      _CheckStatus.warn => ds.expenseColor,
      _CheckStatus.info => theme.colorScheme.primary,
    };

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: statusColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 10),
            MihuuButton(
              label: actionLabel!,
              variant: MihuuButtonVariant.soft,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
