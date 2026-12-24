import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

class WelcomeStoryScreen extends ConsumerStatefulWidget {
  const WelcomeStoryScreen({super.key});

  @override
  ConsumerState<WelcomeStoryScreen> createState() => _WelcomeStoryScreenState();
}

class _WelcomeStoryScreenState extends ConsumerState<WelcomeStoryScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nicknameCtrl = TextEditingController();
  final TextEditingController _balanceCtrl = TextEditingController();
  int _paydayDay = 25;
  int _pageIndex = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _nicknameCtrl.text = profile.nickname;
    _paydayDay = profile.paydayDay;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nicknameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);

    await ref.read(userProfileProvider.notifier).completeOnboarding(
          nickname: _nicknameCtrl.text,
          paydayDay: _paydayDay,
        );

    final initialCash =
        int.tryParse(_balanceCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    if (initialCash > 0) {
      try {
        final cards = await ref.read(cardsListProvider.future);
        final cashCard = cards.cast<CardEntity?>().firstWhere(
              (c) => c?.kind == CardType.cash,
              orElse: () => cards.isNotEmpty ? cards.first : null,
            );
        if (cashCard != null) {
          await ref.read(cardRepositoryProvider).updateCard(
                id: cashCard.id,
                name: cashCard.name,
                kind: cashCard.kind,
                initialBalance: initialCash,
                colorHex: cashCard.colorHex,
                iconKey: cashCard.iconKey,
                isHidden: cashCard.isHidden,
              );
        }
      } on Exception catch (_) {
        // Keep onboarding smooth even if card update fails.
      }
    }

    if (mounted) {
      context.go('/beranda');
    }
  }

  void _nextPage() {
    if (_pageIndex < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    return MihuuThemedScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= _pageIndex
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    if (i < 3) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                children: [
                  _StorySlide(
                    icon: LucideIcons.cat,
                    title: isEn ? 'Hi! I am Mihuu' : 'Halo! Aku Mihuu 🐾',
                    body: isEn
                        ? 'Your tiny companion for tracking daily finances 100% offline, privately, and stress-free.'
                        : 'Teman kecilmu yang siap menemani mencatat keuangan harian secara 100% offline, privat, dan bebas stres.',
                  ),
                  _StorySlide(
                    icon: LucideIcons.heart,
                    title: isEn
                        ? 'What should I call you?'
                        : 'Boleh aku panggil siapa?',
                    body: isEn
                        ? 'So the Home greeting feels warm and personal every day.'
                        : 'Biar sapaan di Beranda terasa hangat dan spesial setiap hari.',
                    child: MihuuTextField(
                      controller: _nicknameCtrl,
                      label: isEn ? 'Nickname' : 'Nama panggilan',
                      hint: isEn
                          ? 'e.g. Alya, Alex, Bestie'
                          : 'Mis. Alya, Sayang, Bestie',
                    ),
                  ),
                  _StorySlide(
                    icon: LucideIcons.calendarHeart,
                    title: isEn
                        ? 'When is your payday?'
                        : 'Kapan tanggal gajianmu?',
                    body: isEn
                        ? 'So Mihuu can gently count down toward the end of the month.'
                        : 'Supaya Mihuu bisa menghitung mundur dengan lembut saat akhir bulan.',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [1, 5, 10, 15, 20, 25, 28].map((day) {
                        return MihuuChip(
                          label: isEn ? 'Day $day' : 'Tgl $day',
                          selected: _paydayDay == day,
                          onTap: () => setState(() => _paydayDay = day),
                        );
                      }).toList(),
                    ),
                  ),
                  _StorySlide(
                    icon: LucideIcons.wallet,
                    title: isEn
                        ? 'Starting cash wallet balance?'
                        : 'Berapa saldo awal di dompet Tunai?',
                    body: isEn
                        ? 'Optional — you can skip or change it anytime in Cards & Wallets.'
                        : 'Opsional — boleh dilewati atau diubah kapan saja di menu Kartu & Dompet.',
                    child: MihuuTextField(
                      controller: _balanceCtrl,
                      label: isEn
                          ? 'Starting cash balance (Rp)'
                          : 'Saldo awal Tunai (Rp)',
                      hint: isEn ? 'e.g. 500.000' : 'Mis. 500.000',
                      keyboardType: TextInputType.number,
                      inputFormatters: const [RupiahInputFormatter()],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (_pageIndex < 3)
                    MihuuButton(
                      label: isEn ? 'Skip' : 'Lewati',
                      variant: MihuuButtonVariant.soft,
                      onPressed: _finish,
                    ),
                  if (_pageIndex < 3) const SizedBox(width: 10),
                  Expanded(
                    child: MihuuButton(
                      label: _pageIndex == 3
                          ? (_saving
                                ? (isEn ? 'Saving...' : 'Menyimpan...')
                                : (isEn
                                      ? 'Start with Mihuu'
                                      : 'Mulai Bareng Mihuu'))
                          : (isEn ? 'Next' : 'Lanjut'),
                      icon: _pageIndex == 3
                          ? LucideIcons.sparkles
                          : LucideIcons.arrowRight,
                      expand: true,
                      onPressed: _saving ? null : _nextPage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StorySlide extends StatelessWidget {
  const _StorySlide({
    required this.icon,
    required this.title,
    required this.body,
    this.child,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 34,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              if (child != null) ...[
                const SizedBox(height: 20),
                child!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
