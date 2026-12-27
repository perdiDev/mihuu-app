import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../widgets/onboarding_features_sheet.dart';
import '../widgets/onboarding_illustrations.dart';

const int _totalPages = 5;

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
    _nicknameCtrl.addListener(_onInputChanged);
    _balanceCtrl.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nicknameCtrl.removeListener(_onInputChanged);
    _balanceCtrl.removeListener(_onInputChanged);
    _pageController.dispose();
    _nicknameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  int get _parsedInitialBalance =>
      int.tryParse(_balanceCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  Future<void> _finish() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    await ref.read(userProfileProvider.notifier).completeOnboarding(
          nickname: _nicknameCtrl.text,
          paydayDay: _paydayDay,
        );

    final initialCash = _parsedInitialBalance;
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
    FocusScope.of(context).unfocus();
    if (_pageIndex < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _previousPage() {
    FocusScope.of(context).unfocus();
    if (_pageIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(
      userProfileProvider.select((p) => (p.language, p.appIconKey)),
    );
    final isEn = profile.$1 == AppLanguage.en;
    final iconKey = profile.$2;
    final isLastPage = _pageIndex == _totalPages - 1;

    return MihuuThemedScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  if (_pageIndex > 0) ...[
                    MihuuIconButton(
                      icon: LucideIcons.arrowLeft,
                      tooltip: isEn ? 'Back' : 'Kembali',
                      onPressed: _previousPage,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < _totalPages; i++) ...[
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
                          if (i < _totalPages - 1) const SizedBox(width: 5),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                children: [
                  _StorySlide(
                    illustration: MihuuHeroIllustration(
                      iconKey: iconKey,
                      isEn: isEn,
                    ),
                    title: isEn ? 'Hi! I am Mihuu' : 'Halo! Aku Mihuu',
                    body: isEn
                        ? 'Your calm companion for daily money tracking — 100% offline, private on your device, and free from ads.'
                        : 'Teman tenangnya dompetmu untuk mencatat keuangan harian — 100% offline, aman di perangkat, dan tanpa iklan.',
                    child: Column(
                      children: [
                        _ValueHighlights(
                          items: [
                            (
                              LucideIcons.wifiOff,
                              isEn
                                  ? 'Works anywhere without internet'
                                  : 'Tetap jalan tanpa koneksi internet',
                            ),
                            (
                              LucideIcons.lock,
                              isEn
                                  ? 'Zero accounts, zero tracking'
                                  : 'Tanpa daftar akun, tanpa pelacakan',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MihuuChip(
                              label: 'Bahasa Indonesia',
                              selected: !isEn,
                              onTap: () => ref
                                  .read(userProfileProvider.notifier)
                                  .setLanguage(AppLanguage.id),
                            ),
                            const SizedBox(width: 8),
                            MihuuChip(
                              label: 'English',
                              selected: isEn,
                              onTap: () => ref
                                  .read(userProfileProvider.notifier)
                                  .setLanguage(AppLanguage.en),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _StorySlide(
                    illustration: MihuuOcrValueIllustration(isEn: isEn),
                    title: isEn
                        ? 'Scan receipts & 36+ tools'
                        : 'Scan struk & 36+ fitur rapi',
                    body: isEn
                        ? 'Turn paper receipts into neat Rupiah records offline, plus budgets, savings, debts, and arisan ready anytime.'
                        : 'Ubah struk belanja jadi catatan Rupiah rapi secara offline, lengkap dengan anggaran, tabungan, hutang, dan arisan.',
                    child: Column(
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _MiniTag(
                              label: isEn ? 'Offline OCR' : 'Scan Struk OCR',
                            ),
                            _MiniTag(label: isEn ? 'Budget' : 'Anggaran'),
                            _MiniTag(label: isEn ? 'Debts' : 'Hutang'),
                            _MiniTag(label: 'Arisan'),
                          ],
                        ),
                        const SizedBox(height: 14),
                        MihuuButton(
                          label: isEn
                              ? 'Explore 32+ more features'
                              : 'Lihat 32+ fitur lainnya',
                          icon: LucideIcons.layoutGrid,
                          variant: MihuuButtonVariant.soft,
                          expand: true,
                          onPressed: () =>
                              showMihuuFeaturesSheet(context, isEn: isEn),
                        ),
                      ],
                    ),
                  ),
                  _StorySlide(
                    illustration: MihuuProfileIllustration(
                      nickname: _nicknameCtrl.text,
                      iconKey: iconKey,
                      isEn: isEn,
                    ),
                    title: isEn
                        ? 'What should I call you?'
                        : 'Boleh aku panggil siapa?',
                    body: isEn
                        ? 'So the Home greeting feels warm and personal every day.'
                        : 'Biar sapaan di Beranda terasa hangat dan personal setiap hari.',
                    child: MihuuTextField(
                      controller: _nicknameCtrl,
                      label: isEn ? 'Nickname (optional)' : 'Nama panggilan (opsional)',
                      hint: isEn
                          ? 'e.g. Alya, Alex, Bestie'
                          : 'Mis. Alya, Raka, Bestie',
                    ),
                  ),
                  _StorySlide(
                    illustration: MihuuPaydayIllustration(
                      paydayDay: _paydayDay,
                      isEn: isEn,
                    ),
                    title: isEn
                        ? 'When is your payday?'
                        : 'Kapan tanggal gajianmu?',
                    body: isEn
                        ? 'So Mihuu can gently count down toward your next payday.'
                        : 'Supaya Mihuu bisa bantu menghitung sisa hari sampai gajian berikutnya.',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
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
                    illustration: MihuuWalletIllustration(
                      balance: _parsedInitialBalance,
                      isEn: isEn,
                    ),
                    title: isEn
                        ? 'Starting cash balance?'
                        : 'Saldo awal dompet Tunai?',
                    body: isEn
                        ? 'Optional — you can skip or adjust it anytime in Cards & Wallets.'
                        : 'Opsional — boleh dilewati atau diubah kapan saja di Kartu & Dompet.',
                    child: _RupiahOnboardingField(
                      controller: _balanceCtrl,
                      label: isEn
                          ? 'Starting cash balance (optional)'
                          : 'Saldo awal Tunai (opsional)',
                      hint: isEn ? 'e.g. 500.000' : 'Mis. 500.000',
                      onSubmitted: (_) => _finish(),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (!isLastPage) ...[
                    MihuuButton(
                      label: isEn ? 'Skip' : 'Lewati',
                      variant: MihuuButtonVariant.soft,
                      onPressed: _saving ? null : _finish,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: MihuuButton(
                      label: isLastPage
                          ? (_saving
                                ? (isEn ? 'Saving...' : 'Menyimpan...')
                                : (isEn
                                      ? 'Start with Mihuu'
                                      : 'Mulai Bareng Mihuu'))
                          : (isEn ? 'Next' : 'Lanjut'),
                      icon: isLastPage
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
    required this.illustration,
    required this.title,
    required this.body,
    this.child,
  });

  final Widget illustration;
  final String title;
  final String body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - 24,
            ),
            child: Center(
              child: MihuuSurfaceCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    illustration,
                    const SizedBox(height: 22),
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
          ),
        );
      },
    );
  }
}

class _ValueHighlights extends StatelessWidget {
  const _ValueHighlights({required this.items});

  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(items[i].$1, size: 16, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    items[i].$2,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (i < items.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _RupiahOnboardingField extends StatelessWidget {
  const _RupiahOnboardingField({
    required this.controller,
    required this.label,
    required this.hint,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cs.onSurface.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            children: [
              Text(
                'Rp ',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onSubmitted: onSubmitted,
                  inputFormatters: const [RupiahInputFormatter()],
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
