import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/app_lock_provider.dart';

class PrivacyLockScreen extends ConsumerStatefulWidget {
  const PrivacyLockScreen({super.key});

  @override
  ConsumerState<PrivacyLockScreen> createState() => _PrivacyLockScreenState();
}

class _PrivacyLockScreenState extends ConsumerState<PrivacyLockScreen> {
  static final _timeFormat = DateFormat('d MMM yyyy • HH:mm', 'id_ID');
  final _pinCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    final pin = _pinCtrl.text.trim();
    if (!RegExp(r'^\d{4}(\d{2})?$').hasMatch(pin)) {
      setState(() => _error = 'PIN harus 4 atau 6 digit angka ya.');
      return;
    }
    setState(() => _error = null);
    await ref.read(appLockProvider.notifier).setPin(pin);
    _pinCtrl.clear();
    if (mounted) {
      showMihuuToast(context, 'Kunci PIN berhasil diaktifkan!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockState = ref.watch(appLockProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Kunci Privasi',
            subtitle: 'Lindungi saldo dan catatanmu saat HP dipinjam',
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
                            lockState.isEnabled
                                ? LucideIcons.shieldCheck
                                : LucideIcons.lock,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            lockState.isEnabled
                                ? 'Kunci PIN Aktif'
                                : 'Atur PIN Baru',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      MihuuTextField(
                        controller: _pinCtrl,
                        label: lockState.isEnabled
                            ? 'Ganti PIN (4 atau 6 digit)'
                            : 'PIN (4 atau 6 digit)',
                        hint: 'Mis. 1234',
                        textCapitalization: TextCapitalization.none,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 14),
                      MihuuButton(
                        label: lockState.isEnabled
                            ? 'Simpan PIN Baru'
                            : 'Aktifkan Kunci PIN',
                        icon: LucideIcons.check,
                        expand: true,
                        onPressed: _savePin,
                      ),
                      if (lockState.isEnabled) ...[
                        const SizedBox(height: 8),
                        MihuuButton(
                          label: 'Matikan Kunci Privasi',
                          variant: MihuuButtonVariant.secondary,
                          expand: true,
                          onPressed: () async {
                            await ref
                                .read(appLockProvider.notifier)
                                .disableLock();
                            if (context.mounted) {
                              showMihuuToast(context, 'Kunci privasi dimatikan.');
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                if (lockState.isEnabled) ...[
                  const SizedBox(height: 14),
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.fingerprint,
                          size: 22,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sidik Jari / Biometrik',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Buka Mihuu lebih cepat pakai biometrik perangkat.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        MihuuChip(
                          label: lockState.biometricEnabled ? 'Aktif' : 'Mati',
                          selected: lockState.biometricEnabled,
                          onTap: () => ref
                              .read(appLockProvider.notifier)
                              .setBiometricEnabled(!lockState.biometricEnabled),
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
                              LucideIcons.timer,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jeda Kunci PIN Pintar',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Kapan PIN diminta ulang saat pindah aplikasi sementara (mis. salin dari m-banking).',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final period in AutoLockGracePeriod.values)
                              MihuuChip(
                                label: period.label,
                                selected: lockState.gracePeriod == period,
                                onTap: () => ref
                                    .read(appLockProvider.notifier)
                                    .setGracePeriod(period),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.eyeOff,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sensor Otomatis di Recent Apps',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tutup pratinjau Mihuu saat berpindah aplikasi.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MihuuChip(
                        label:
                            lockState.privacyShieldEnabled ? 'Aktif' : 'Mati',
                        selected: lockState.privacyShieldEnabled,
                        onTap: () => ref
                            .read(appLockProvider.notifier)
                            .setPrivacyShieldEnabled(
                              !lockState.privacyShieldEnabled,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'Log Akses PIN Lokal',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (lockState.auditLog.isNotEmpty)
                      MihuuPressable(
                        onTap: () async {
                          await ref
                              .read(appLockProvider.notifier)
                              .clearAuditLog();
                          if (context.mounted) {
                            showMihuuToast(context, 'Log akses dibersihkan.');
                          }
                        },
                        child: Text(
                          'Bersihkan',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: ds.expenseColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (lockState.auditLog.isEmpty)
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Belum ada riwayat akses PIN. Semua log disimpan 100% lokal di perangkatmu.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < lockState.auditLog.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.06),
                            ),
                          _AuditLogRow(
                            entry: lockState.auditLog[i],
                            formattedTime: _timeFormat.format(
                              lockState.auditLog[i].timestampUtc.toLocal(),
                            ),
                          ),
                        ],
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

class _AuditLogRow extends StatelessWidget {
  const _AuditLogRow({
    required this.entry,
    required this.formattedTime,
  });

  final PrivacyAuditEntry entry;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isFailed = entry.event == PrivacyAuditEvent.failedPin;
    final isUnlock = entry.event == PrivacyAuditEvent.unlockedPin ||
        entry.event == PrivacyAuditEvent.unlockedBiometric;
    final accent = isFailed
        ? ds.expenseColor
        : (isUnlock ? ds.incomeColor : theme.colorScheme.onSurfaceVariant);
    final icon = isFailed
        ? LucideIcons.shieldAlert
        : (isUnlock ? LucideIcons.shieldCheck : LucideIcons.lock);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.event.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isFailed ? ds.expenseColor : null,
                  ),
                ),
                Text(
                  formattedTime,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
