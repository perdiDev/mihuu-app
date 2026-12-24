import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';

/// About card with a hidden Easter Egg: tap the Mihuu cat logo 5 times
/// to open a secret heartfelt letter.
class AboutMihuuEasterEggCard extends StatefulWidget {
  const AboutMihuuEasterEggCard({super.key, this.nickname = ''});

  final String nickname;

  @override
  State<AboutMihuuEasterEggCard> createState() =>
      _AboutMihuuEasterEggCardState();
}

class _AboutMihuuEasterEggCardState extends State<AboutMihuuEasterEggCard> {
  static const int _targetTaps = 5;
  int _tapCount = 0;
  DateTime? _lastTap;

  void _onLogoTap() {
    final now = DateTime.now();
    if (_lastTap != null && now.difference(_lastTap!).inSeconds > 3) {
      _tapCount = 0;
    }
    _lastTap = now;

    setState(() {
      _tapCount += 1;
    });

    if (_tapCount >= _targetTaps) {
      setState(() => _tapCount = 0);
      showSecretLetterDialog(context, nickname: widget.nickname);
    } else if (_tapCount >= 2) {
      final remaining = _targetTaps - _tapCount;
      showMihuuToast(
        context,
        'Meow~ ketuk $remaining kali lagi buat buka kejutan!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          MihuuPressable(
            onTap: _onLogoTap,
            pressedScale: 0.88,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                LucideIcons.cat,
                color: colorScheme.primary,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mihuu • 100% Offline & Privat',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Semua catatan dan tema tersimpan aman di perangkatmu.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Versi 1.0.0 • Dibuat dengan sepenuh hati',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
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

Future<void> showSecretLetterDialog(
  BuildContext context, {
  String nickname = '',
}) {
  final greeting = nickname.trim().isEmpty ? 'Kamu yang tersayang' : nickname.trim();

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final ds = MihuuDesignSystem.of(dialogContext);

      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: ds.cardShadows,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    LucideIcons.heart,
                    size: 28,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Surat Rahasia dari Mihuu',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Untuk $greeting',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.16),
                  ),
                ),
                child: Text(
                  'Hai $greeting,\n\n'
                  'Terima kasih sudah rajin merawat diri dan mencatat hal-hal kecil setiap hari. '
                  'Mihuu dibuat bukan cuma buat ngitung uang, tapi biar kamu selalu punya ruang yang tenang, manis, '
                  'dan nggak bikin pusing.\n\n'
                  'Kalau hari ini terasa berat atau habis jajan dikit di luar rencana, nggak apa-apa banget. '
                  'Besok kita mulai pelan-pelan lagi ya. Kamu hebat banget!',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.55,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '— Dengan sayang, pembuat Mihuu',
                textAlign: TextAlign.right,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              MihuuButton(
                label: 'Simpan di Hati',
                icon: LucideIcons.sparkles,
                expand: true,
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
