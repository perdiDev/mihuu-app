import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Ikon Aplikasi',
            subtitle: 'Pilih wajah kucing Mihuu favoritmu di layar utama',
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
                                ? 'Ikon "${option.label}" aktif! Cek layar utama HP ya.'
                                : 'Gaya ikon "${option.label}" disimpan (aktif di perangkat Android).',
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
                          'Di beberapa HP Android, perubahan ikon butuh beberapa detik sampai launcher memperbarui layar utama.',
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
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: Color(option.backgroundHex),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Color(option.accentHex).withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: CustomPaint(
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
    final accent = Color(option.accentHex);
    final earColor = Color(option.earHex);
    final eyeColor = option.darkEyes ? const Color(0xFF2B2B2E) : Colors.white;

    final earPaint = Paint()..color = earColor;
    final leftEar = Path()
      ..moveTo(w * 0.22, h * 0.44)
      ..lineTo(w * 0.26, h * 0.18)
      ..lineTo(w * 0.43, h * 0.34)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.78, h * 0.44)
      ..lineTo(w * 0.74, h * 0.18)
      ..lineTo(w * 0.57, h * 0.34)
      ..close();
    canvas.drawPath(leftEar, earPaint);
    canvas.drawPath(rightEar, earPaint);

    final headPaint = Paint()..color = accent.withValues(alpha: 0.9);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.56),
        width: w * 0.62,
        height: h * 0.48,
      ),
      headPaint,
    );

    final eyePaint = Paint()..color = eyeColor;
    canvas.drawCircle(Offset(w * 0.39, h * 0.54), w * 0.045, eyePaint);
    canvas.drawCircle(Offset(w * 0.61, h * 0.54), w * 0.045, eyePaint);

    final smilePaint = Paint()
      ..color = eyeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final mouth = Path()
      ..moveTo(w * 0.45, h * 0.63)
      ..quadraticBezierTo(w * 0.5, h * 0.68, w * 0.55, h * 0.63);
    canvas.drawPath(mouth, smilePaint);

    final cheekPaint = Paint()
      ..color = const Color(0xFFFFA5B4).withValues(alpha: 0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.31, h * 0.62),
        width: w * 0.1,
        height: h * 0.06,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.69, h * 0.62),
        width: w * 0.1,
        height: h * 0.06,
      ),
      cheekPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CatIconPainter oldDelegate) =>
      oldDelegate.option.key != option.key;
}
