import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/app_icon_service.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

class AppIconScreen extends ConsumerWidget {
  const AppIconScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeKey = ref.watch(
      userProfileProvider.select((s) => s.appIconKey),
    );
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'App Icon' : 'Ikon Aplikasi',
            subtitle: isEn
                ? 'Choose your favorite Mihuu cat face for the home screen'
                : 'Pilih wajah kucing Mihuu favoritmu di layar utama',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: mihuuAppIconOptions.length,
                  itemBuilder: (context, index) {
                    final option = mihuuAppIconOptions[index];
                    final isSelected = option.key == activeKey;
                    return _AppIconTile(
                      option: option,
                      isSelected: isSelected,
                      onTap: () async {
                        if (isSelected) return;
                        final confirmed = await showMihuuConfirmDialog(
                          context,
                          title: isEn
                              ? 'Change App Icon?'
                              : 'Ganti Ikon Aplikasi?',
                          message: isEn
                              ? 'To apply the "${option.label}" icon, the app needs to be closed and reopened so the launcher updates your home screen. Continue?'
                              : 'Untuk menerapkan ikon "${option.label}", aplikasi perlu ditutup dan dibuka kembali agar launcher memperbarui layar utama. Lanjutkan?',
                          cancelLabel: isEn ? 'Cancel' : 'Batal',
                          confirmLabel: isEn ? 'Change Icon' : 'Ganti Ikon',
                          destructive: false,
                        );
                        if (!confirmed || !context.mounted) return;
                        await ref
                            .read(userProfileProvider.notifier)
                            .setAppIconKey(option.key);
                        final ok = await ref
                            .read(appIconServiceProvider)
                            .setIcon(option.key);
                        if (context.mounted) {
                          showMihuuToast(
                            context,
                            ok
                                ? (isEn
                                    ? 'Icon "${option.label}" is active! Reopen the app if needed.'
                                    : 'Ikon "${option.label}" aktif! Tutup lalu buka ulang aplikasi ya.')
                                : (isEn
                                    ? 'Icon style "${option.label}" saved (active on Android devices).'
                                    : 'Gaya ikon "${option.label}" disimpan (aktif di perangkat Android).'),
                          );
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.info,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isEn
                              ? 'On some Android phones, icon changes may take a few seconds for the launcher to refresh the home screen.'
                              : 'Di beberapa HP Android, perubahan ikon butuh beberapa detik sampai launcher memperbarui layar utama.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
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

class _AppIconTile extends StatelessWidget {
  const _AppIconTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final MihuuAppIconOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(ds.cardRadius),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: Color(option.backgroundHex),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Color(option.accentHex).withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: option.assetPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            option.assetPath!,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.medium,
                          ),
                        )
                      : CustomPaint(
                          painter: _CatIconPainter(option: option),
                        ),
                ),
                if (isSelected)
                  Positioned(
                    right: -5,
                    top: -5,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.check,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              option.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatIconPainter extends CustomPainter {
  const _CatIconPainter({required this.option});

  final MihuuAppIconOption option;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final headColor = Color(option.accentHex);
    final innerEarColor = Color(option.earHex);
    final featureColor =
        option.darkEyes ? const Color(0xFF4A342E) : Colors.white;
    final outlinePaint = Paint()
      ..color = featureColor.withValues(alpha: option.darkEyes ? 0.55 : 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Rounded outer ears
    final leftEar = Path()
      ..moveTo(w * 0.21, h * 0.46)
      ..quadraticBezierTo(w * 0.19, h * 0.19, w * 0.27, h * 0.19)
      ..quadraticBezierTo(w * 0.36, h * 0.20, w * 0.43, h * 0.35)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.79, h * 0.46)
      ..quadraticBezierTo(w * 0.81, h * 0.19, w * 0.73, h * 0.19)
      ..quadraticBezierTo(w * 0.64, h * 0.20, w * 0.57, h * 0.35)
      ..close();

    final headPaint = Paint()..color = headColor;
    canvas.drawPath(leftEar, headPaint);
    canvas.drawPath(rightEar, headPaint);
    canvas.drawPath(leftEar, outlinePaint);
    canvas.drawPath(rightEar, outlinePaint);

    // Soft inner ears
    final innerEarPaint = Paint()..color = innerEarColor;
    final leftInnerEar = Path()
      ..moveTo(w * 0.26, h * 0.40)
      ..quadraticBezierTo(w * 0.26, h * 0.26, w * 0.30, h * 0.26)
      ..quadraticBezierTo(w * 0.35, h * 0.27, w * 0.39, h * 0.35)
      ..close();
    final rightInnerEar = Path()
      ..moveTo(w * 0.74, h * 0.40)
      ..quadraticBezierTo(w * 0.74, h * 0.26, w * 0.70, h * 0.26)
      ..quadraticBezierTo(w * 0.65, h * 0.27, w * 0.61, h * 0.35)
      ..close();
    canvas.drawPath(leftInnerEar, innerEarPaint);
    canvas.drawPath(rightInnerEar, innerEarPaint);

    // Chubby kawaii cat head
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.56),
      width: w * 0.68,
      height: h * 0.52,
    );
    canvas.drawOval(headRect, headPaint);

    // Soft cream muzzle highlight for extra cuteness
    final muzzlePaint = Paint()
      ..color = Colors.white.withValues(alpha: option.darkEyes ? 0.34 : 0.14);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.65),
        width: w * 0.34,
        height: h * 0.20,
      ),
      muzzlePaint,
    );

    canvas.drawOval(headRect, outlinePaint);

    // Forehead tabby stripes
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: option.darkEyes ? 0.28 : 0.16)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.5, h * 0.33),
      Offset(w * 0.5, h * 0.40),
      stripePaint,
    );
    canvas.drawLine(
      Offset(w * 0.42, h * 0.34),
      Offset(w * 0.44, h * 0.39),
      stripePaint,
    );
    canvas.drawLine(
      Offset(w * 0.58, h * 0.34),
      Offset(w * 0.56, h * 0.39),
      stripePaint,
    );

    // Eyes (happy arcs or sparkly round eyes)
    if (option.happyEyes) {
      final eyeArcPaint = Paint()
        ..color = featureColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      final leftEye = Path()
        ..moveTo(w * 0.32, h * 0.55)
        ..quadraticBezierTo(w * 0.37, h * 0.47, w * 0.42, h * 0.55);
      final rightEye = Path()
        ..moveTo(w * 0.58, h * 0.55)
        ..quadraticBezierTo(w * 0.63, h * 0.47, w * 0.68, h * 0.55);
      canvas.drawPath(leftEye, eyeArcPaint);
      canvas.drawPath(rightEye, eyeArcPaint);
    } else {
      final eyePaint = Paint()..color = featureColor;
      final sparklePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(w * 0.37, h * 0.53), w * 0.055, eyePaint);
      canvas.drawCircle(Offset(w * 0.63, h * 0.53), w * 0.055, eyePaint);
      canvas.drawCircle(Offset(w * 0.355, h * 0.51), w * 0.02, sparklePaint);
      canvas.drawCircle(Offset(w * 0.615, h * 0.51), w * 0.02, sparklePaint);
    }

    // Rosy blush cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8FAB).withValues(alpha: 0.48);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.28, h * 0.62),
        width: w * 0.13,
        height: h * 0.075,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.72, h * 0.62),
        width: w * 0.13,
        height: h * 0.075,
      ),
      cheekPaint,
    );

    // Tiny pink nose
    final nosePaint = Paint()..color = const Color(0xFFF28B9C);
    final nosePath = Path()
      ..moveTo(w * 0.47, h * 0.59)
      ..lineTo(w * 0.53, h * 0.59)
      ..quadraticBezierTo(w * 0.5, h * 0.63, w * 0.47, h * 0.59)
      ..close();
    canvas.drawPath(nosePath, nosePaint);

    // Cute "w" cat mouth
    final mouthPaint = Paint()
      ..color = featureColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final mouth = Path()
      ..moveTo(w * 0.43, h * 0.64)
      ..quadraticBezierTo(w * 0.465, h * 0.69, w * 0.5, h * 0.635)
      ..quadraticBezierTo(w * 0.535, h * 0.69, w * 0.57, h * 0.64);
    canvas.drawPath(mouth, mouthPaint);

    // Delicate whiskers
    final whiskerPaint = Paint()
      ..color = featureColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.11, h * 0.57),
      Offset(w * 0.21, h * 0.59),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(w * 0.11, h * 0.65),
      Offset(w * 0.21, h * 0.63),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(w * 0.89, h * 0.57),
      Offset(w * 0.79, h * 0.59),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(w * 0.89, h * 0.65),
      Offset(w * 0.79, h * 0.63),
      whiskerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CatIconPainter oldDelegate) =>
      oldDelegate.option.key != option.key;
}
