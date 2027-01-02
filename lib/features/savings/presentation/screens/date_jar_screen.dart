import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/pastel_confetti_overlay.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

class DateJarScreen extends ConsumerStatefulWidget {
  const DateJarScreen({super.key});

  @override
  ConsumerState<DateJarScreen> createState() => _DateJarScreenState();
}

class _DateJarScreenState extends ConsumerState<DateJarScreen> {
  int _confettiCount = 0;

  static final _dateFmt = DateFormat('d MMMM yyyy', 'id_ID');
  static const _datePresets = [
    (title: 'Nonton Bioskop + Dinner', target: 350000),
    (title: 'Coffee Date Santai', target: 120000),
    (title: 'Staycation Akhir Pekan', target: 1200000),
    (title: 'Picnic Sore Estetik', target: 200000),
    (title: 'Makan Malam Spesial', target: 500000),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;
      ref.read(soundEffectsServiceProvider).playSoftMeow(enabled: soundEnabled);
    });
  }

  Future<void> _deposit(int amount) async {
    final profile = ref.read(userProfileProvider);
    final wasDone = profile.dateJarCurrentAmount >= profile.dateJarTargetAmount;
    final next = profile.dateJarCurrentAmount + amount;
    await ref.read(userProfileProvider.notifier).updateDateJar(
          currentAmount: next,
        );
    HapticFeedback.lightImpact();
    final nowDone = next >= profile.dateJarTargetAmount;
    final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;
    if (!wasDone && nowDone && mounted) {
      setState(() => _confettiCount++);
      await ref
          .read(soundEffectsServiceProvider)
          .playGoalCelebration(enabled: soundEnabled);
      if (mounted) {
        final isEn = profile.language == AppLanguage.en;
        showMihuuToast(
          context,
          isEn
              ? 'Yay! Date fund goal reached!'
              : 'Yeay! Dana kencan sudah cukup!',
        );
      }
    } else if (mounted) {
      await ref
          .read(soundEffectsServiceProvider)
          .playCoinCling(enabled: soundEnabled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final isEn = profile.language == AppLanguage.en;
    final activeDateFmt =
        isEn ? DateFormat('d MMMM yyyy', 'en_US') : _dateFmt;
    final theme = Theme.of(context);
    final rose = const Color(0xFFD96C8C);
    final roseSoft = const Color(0xFFFFF0F5);
    final pct = profile.dateJarTargetAmount <= 0
        ? 0
        : ((profile.dateJarCurrentAmount * 100 +
                    profile.dateJarTargetAmount ~/ 2) ~/
                profile.dateJarTargetAmount)
            .clamp(0, 100);
    final remaining =
        (profile.dateJarTargetAmount - profile.dateJarCurrentAmount)
            .clamp(0, profile.dateJarTargetAmount);

    final specialDate = profile.specialDayDate;
    int? daysUntilSpecial;
    if (specialDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      DateTime safeDate(int year, int month, int day) {
        final lastDay = DateTime(year, month + 1, 0).day;
        return DateTime(year, month, day > lastDay ? lastDay : day);
      }

      var next = safeDate(now.year, specialDate.month, specialDate.day);
      if (next.isBefore(today)) {
        next = safeDate(now.year + 1, specialDate.month, specialDate.day);
      }
      daysUntilSpecial = next.difference(today).inDays;
    }

    return PastelConfettiOverlay(
      triggerCount: _confettiCount,
      child: MihuuThemedScaffold(
        body: Column(
          children: [
            MihuuHeader(
              title: 'Date Jar',
              subtitle: isEn
                  ? 'Date savings jar & special day countdown'
                  : 'Celengan kencan & hitung mundur hari spesial',
              showBack: true,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                children: [
                  // Special Day Countdown Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: roseSoft,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: rose.withValues(alpha: 0.28),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: rose.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            LucideIcons.heart,
                            color: rose,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.specialDayLabel,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: rose,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                daysUntilSpecial == null
                                    ? (isEn ? 'Not set yet' : 'Belum diatur')
                                    : daysUntilSpecial == 0
                                        ? (isEn
                                            ? 'Today is the special day!'
                                            : 'Hari ini hari spesial!')
                                        : (isEn
                                            ? '$daysUntilSpecial days left'
                                            : '$daysUntilSpecial hari lagi'),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF4A2130),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              if (specialDate != null)
                                Text(
                                  activeDateFmt.format(specialDate),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFF7D4A5A),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        MihuuIconButton(
                          icon: LucideIcons.calendarHeart,
                          tooltip: isEn ? 'Set Special Day' : 'Atur Hari Spesial',
                          size: 40,
                          color: rose,
                          onPressed: () =>
                              _showSpecialDaySheet(context, isEn: isEn),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date Jar Goal Card
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isEn
                                        ? 'Active Date Goal'
                                        : 'Target Kencan Aktif',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.dateJarTitle,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$pct%',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: rose,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: SizedBox(
                            height: 12,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(color: rose.withValues(alpha: 0.14)),
                                FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: pct / 100.0,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: rose,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${CurrencyFormatter.format(profile.dateJarCurrentAmount)} / ${CurrencyFormatter.format(profile.dateJarTargetAmount)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          remaining == 0
                              ? (isEn
                                  ? 'Date fund is ready! Have a great time'
                                  : 'Dana kencan siap dipakai! Selamat bersenang-senang')
                              : (isEn
                                  ? '${CurrencyFormatter.format(remaining)} left to go'
                                  : 'Kurang ${CurrencyFormatter.format(remaining)} lagi'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: remaining == 0
                                ? const Color(0xFF2E7D5B)
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isEn ? 'Quick Deposit' : 'Isi Cepat',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [20000, 50000, 100000, 250000]
                              .map((val) {
                            return MihuuChip(
                              label: '+${CurrencyFormatter.format(val)}',
                              icon: LucideIcons.plus,
                              selected: false,
                              onTap: () => _deposit(val),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: MihuuButton(
                                label: isEn ? 'Set Goal' : 'Atur Target',
                                icon: LucideIcons.pencil,
                                variant: MihuuButtonVariant.secondary,
                                height: 42,
                                onPressed: () =>
                                    _showTargetSheet(context, isEn: isEn),
                              ),
                            ),
                            if (profile.dateJarCurrentAmount > 0) ...[
                              const SizedBox(width: 8),
                              MihuuButton(
                                label: 'Reset',
                                variant: MihuuButtonVariant.soft,
                                height: 42,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                onPressed: () async {
                                  final ok = await showMihuuConfirmDialog(
                                    context,
                                    title: isEn
                                        ? 'Reset Date Jar?'
                                        : 'Reset Date Jar?',
                                    message: isEn
                                        ? 'Date Jar balance will be reset to Rp0 after the date.'
                                        : 'Saldo Date Jar akan dikembalikan ke Rp0 setelah kencan selesai.',
                                  );
                                  if (ok) {
                                    await ref
                                        .read(userProfileProvider.notifier)
                                        .updateDateJar(currentAmount: 0);
                                  }
                                },
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Quick Date Ideas' : 'Ide Kencan Cepat',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final preset in _datePresets) ...[
                    MihuuPressable(
                      onTap: () => ref
                          .read(userProfileProvider.notifier)
                          .updateDateJar(
                            title: preset.title,
                            targetAmount: preset.target,
                          ),
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.sparkles, size: 17, color: rose),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                preset.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(preset.target),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: rose,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTargetSheet(BuildContext context, {required bool isEn}) {
    final profile = ref.read(userProfileProvider);
    final titleCtrl = TextEditingController(text: profile.dateJarTitle);
    final targetCtrl =
        TextEditingController(text: profile.dateJarTargetAmount.toString());

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final ds = MihuuDesignSystem.of(sheetContext);
        final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Container(
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEn ? 'Set Date Jar Goal' : 'Atur Target Date Jar',
                style: Theme.of(sheetContext)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              MihuuTextField(
                controller: titleCtrl,
                label: isEn ? 'Activity Name' : 'Nama Kegiatan',
                hint: isEn
                    ? 'e.g. Movie + Dinner'
                    : 'Mis. Nonton Bioskop + Dinner',
              ),
              const SizedBox(height: 10),
              MihuuTextField(
                controller: targetCtrl,
                label: isEn ? 'Target Budget (Rp)' : 'Target Biaya (Rp)',
                hint: '350000',
                textCapitalization: TextCapitalization.none,
              ),
              const SizedBox(height: 16),
              MihuuButton(
                label: isEn ? 'Save Goal' : 'Simpan Target',
                icon: LucideIcons.check,
                expand: true,
                onPressed: () async {
                  final target = int.tryParse(
                    targetCtrl.text.replaceAll(RegExp(r'\D'), ''),
                  );
                  if (target == null || target <= 0) return;
                  await ref.read(userProfileProvider.notifier).updateDateJar(
                        title: titleCtrl.text,
                        targetAmount: target,
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showSpecialDaySheet(
    BuildContext context, {
    required bool isEn,
  }) {
    final profile = ref.read(userProfileProvider);
    final labelCtrl = TextEditingController(text: profile.specialDayLabel);
    var selectedDate =
        profile.specialDayDate ?? DateTime.now().add(const Duration(days: 60));
    final activeDateFmt =
        isEn ? DateFormat('d MMMM yyyy', 'en_US') : _dateFmt;

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final ds = MihuuDesignSystem.of(sheetContext);
            final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
            return Container(
              decoration: BoxDecoration(
                color: ds.cardBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEn ? 'Set Special Day' : 'Atur Hari Spesial',
                    style: Theme.of(sheetContext)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  MihuuTextField(
                    controller: labelCtrl,
                    label: isEn ? 'Occasion Name' : 'Nama Momen',
                    hint: isEn
                        ? 'e.g. Anniversary, Birthday'
                        : 'Mis. Anniversary, Ulang Tahun',
                  ),
                  const SizedBox(height: 12),
                  MihuuButton(
                    label: isEn
                        ? 'Date: ${activeDateFmt.format(selectedDate)}'
                        : 'Tanggal: ${activeDateFmt.format(selectedDate)}',
                    icon: LucideIcons.calendar,
                    variant: MihuuButtonVariant.secondary,
                    expand: true,
                    onPressed: () async {
                      final now = DateTime.now();
                      final minDate = DateTime(1920);
                      final maxDate = DateTime(now.year + 10, 12, 31);
                      final safeInitial = selectedDate.isBefore(minDate)
                          ? minDate
                          : (selectedDate.isAfter(maxDate)
                              ? maxDate
                              : selectedDate);
                      final picked = await showDatePicker(
                        context: sheetContext,
                        initialDate: safeInitial,
                        firstDate: minDate,
                        lastDate: maxDate,
                      );
                      if (picked != null) {
                        setSheetState(() => selectedDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  MihuuButton(
                    label: isEn ? 'Save Special Day' : 'Simpan Hari Spesial',
                    icon: LucideIcons.heart,
                    expand: true,
                    onPressed: () async {
                      await ref
                          .read(userProfileProvider.notifier)
                          .updateDateJar(
                            specialDayLabel: labelCtrl.text,
                            specialDayDate: selectedDate,
                          );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
