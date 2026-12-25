import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../domain/entities/home_widget_config.dart';
import '../../domain/entities/shortcut_widget_config.dart';
import '../providers/home_widget_provider.dart';
import '../widgets/home_widget_live_preview.dart';
import '../widgets/shortcut_widget_live_preview.dart';
import '../widgets/shortcut_widget_settings_section.dart';
import '../widgets/widget_appearance_section.dart';
import '../widgets/widget_character_section.dart';
import '../widgets/widget_function_section.dart';

class HomeWidgetStudioScreen extends ConsumerStatefulWidget {
  const HomeWidgetStudioScreen({super.key});

  @override
  ConsumerState<HomeWidgetStudioScreen> createState() =>
      _HomeWidgetStudioScreenState();
}

class _HomeWidgetStudioScreenState
    extends ConsumerState<HomeWidgetStudioScreen> {
  int _tabIndex = 0;
  bool _isCustomizing = false;
  HomeWidgetSizeVariant _previewVariant = HomeWidgetSizeVariant.full;
  HomeShortcutWidgetKind? _selectedShortcutKind;
  bool _saving = false;

  void _openWidgetCustomization({
    HomeShortcutWidgetKind? shortcutKind,
    HomeWidgetSizeVariant variant = HomeWidgetSizeVariant.full,
  }) {
    setState(() {
      _selectedShortcutKind = shortcutKind;
      _previewVariant = variant;
      _isCustomizing = true;
    });
  }

  void _backToGrid() {
    setState(() => _isCustomizing = false);
  }

  String _selectedWidgetTitle(HomeShortcutWidgetKind? shortcutKind) {
    if (shortcutKind != null) {
      return '${shortcutKind.displayName} · ${shortcutKind.sizeLabel}';
    }
    return _previewVariant == HomeWidgetSizeVariant.compact
        ? 'Widget Mini · 2×2'
        : 'Widget Utama · 4×2';
  }

  Future<void> _saveAndSync() async {
    setState(() => _saving = true);
    await ref.read(homeWidgetControllerProvider.notifier).saveAndSync();
    await ref.read(shortcutWidgetsControllerProvider.notifier).saveAndSync();
    if (!mounted) return;
    setState(() => _saving = false);
    showMihuuToast(context, 'Semua pengaturan widget berhasil diterapkan');
  }

  Future<void> _pinWidget() async {
    final shortcutKind = _selectedShortcutKind;
    final pinned = shortcutKind != null
        ? await ref
            .read(shortcutWidgetsControllerProvider.notifier)
            .requestPin(shortcutKind)
        : await ref
            .read(homeWidgetControllerProvider.notifier)
            .requestPinWidget(variant: _previewVariant);
    if (!mounted) return;
    if (pinned) {
      showMihuuToast(context, 'Konfirmasi pemasangan widget di layar utama ya');
    } else {
      showMihuuToast(
        context,
        'Tekan lama layar utama HP lalu pilih Widget → Mihuu',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(homeWidgetControllerProvider);
    final controller = ref.read(homeWidgetControllerProvider.notifier);
    final allShortcuts = ref.watch(shortcutWidgetsControllerProvider);
    final shortcutsController =
        ref.read(shortcutWidgetsControllerProvider.notifier);
    final summaryAsync = ref.watch(currentMonthDashboardSummaryProvider);
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);

    final summary = summaryAsync.asData?.value;
    final balance = summary?.balance ?? 1250000;
    final totalIncome = summary?.totalIncome ?? 2500000;
    final totalExpense = summary?.totalExpense ?? 1250000;
    final now = DateTime.now();
    final todayExpense = summary?.recentTransactions
            .where(
              (tx) =>
                  tx.occurredAt.year == now.year &&
                  tx.occurredAt.month == now.month &&
                  tx.occurredAt.day == now.day &&
                  tx.type.name == 'expense',
            )
            .fold<int>(0, (sum, tx) => sum + tx.amount) ??
        45000;

    final selectedShortcutKind = _selectedShortcutKind;
    final selectedShortcutConfig = selectedShortcutKind == null
        ? null
        : allShortcuts.forKind(selectedShortcutKind);

    if (!_isCustomizing) {
      final entries = <_WidgetCatalogEntry>[
        _WidgetCatalogEntry(
          title: 'Utama',
          sizeLabel: '4×2',
          subtitle: 'Saldo, arus kas & tombol aksi',
          badge: 'Utama',
          preview: HomeWidgetLivePreview(
            config: config,
            variant: HomeWidgetSizeVariant.full,
            balance: balance,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            todayExpense: todayExpense,
            showFrame: false,
          ),
          onTap: () => _openWidgetCustomization(
            variant: HomeWidgetSizeVariant.full,
          ),
        ),
        _WidgetCatalogEntry(
          title: 'Mini',
          sizeLabel: '2×2',
          subtitle: 'Saldo ringkas & 1 tombol cepat',
          badge: 'Utama',
          preview: HomeWidgetLivePreview(
            config: config,
            variant: HomeWidgetSizeVariant.compact,
            balance: balance,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            todayExpense: todayExpense,
            showFrame: false,
          ),
          onTap: () => _openWidgetCustomization(
            variant: HomeWidgetSizeVariant.compact,
          ),
        ),
        for (final kind in HomeShortcutWidgetKind.values)
          () {
            final sc = allShortcuts.forKind(kind);
            return _WidgetCatalogEntry(
              title: kind.displayName,
              sizeLabel: kind.sizeLabel,
              subtitle: kind.subtitle,
              badge: sc.useGlobalStyle ? 'Global' : 'Khusus',
              preview: ShortcutWidgetLivePreview(
                shortcutConfig: sc,
                globalConfig: config,
                showFrame: false,
              ),
              onTap: () => _openWidgetCustomization(shortcutKind: kind),
            );
          }(),
      ];

      return MihuuThemedScaffold(
        body: Column(
          children: [
            const MihuuHeader(
              title: 'Widget Layar Utama',
              subtitle: 'Pilih widget untuk diatur & dipasang',
              showBack: true,
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: entries.length,
                itemBuilder: (context, index) =>
                    _WidgetGridCard(entry: entries[index]),
              ),
            ),
          ],
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToGrid();
      },
      child: MihuuThemedScaffold(
        body: Column(
          children: [
            MihuuHeader(
              title: _selectedWidgetTitle(selectedShortcutKind),
              subtitle: 'Atur tampilan, karakter & fungsi widget',
              showBack: true,
              onBack: _backToGrid,
              trailing: MihuuIconButton(
                icon: LucideIcons.rotateCcw,
                tooltip: 'Reset default',
                onPressed: () {
                  if (selectedShortcutKind != null) {
                    shortcutsController.resetWidget(selectedShortcutKind);
                  } else {
                    controller.resetDefaults();
                  }
                  showMihuuToast(context, 'Dikembalikan ke pengaturan bawaan');
                },
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (selectedShortcutConfig != null) ...[
                  ShortcutWidgetLivePreview(
                    shortcutConfig: selectedShortcutConfig,
                    globalConfig: config,
                  ),
                  const SizedBox(height: 16),
                  ShortcutWidgetSettingsSection(
                    shortcutConfig: selectedShortcutConfig,
                    globalConfig: config,
                    onChanged: shortcutsController.updateWidget,
                    onFollowActiveTheme: () {
                      final themeState = ref.read(appThemeProvider);
                      final mappedChar = switch (ds.mascotCharacter) {
                        MihuuMascotCharacter.moonCat =>
                          HomeWidgetCharacter.moonCat,
                        MihuuMascotCharacter.strawberryCat =>
                          HomeWidgetCharacter.strawberryCat,
                        MihuuMascotCharacter.bear => HomeWidgetCharacter.bear,
                        _ => HomeWidgetCharacter.pastelCat,
                      };
                      shortcutsController.updateWidget(
                        selectedShortcutConfig.copyWith(
                          customStyle:
                              selectedShortcutConfig.customStyle.copyWith(
                            backgroundColorValue: ds.cardBackground.toARGB32(),
                            textColorValue:
                                theme.colorScheme.onSurface.toARGB32(),
                            accentColorValue:
                                theme.colorScheme.primary.toARGB32(),
                            character: mappedChar,
                            characterEnabled:
                                ds.mascotCharacter != MihuuMascotCharacter.none,
                            fontFamilyName:
                                themeState.fontFamily.familyName ?? '',
                          ),
                        ),
                      );
                      showMihuuToast(
                        context,
                        'Warna & karakter mengikuti tema aktif',
                      );
                    },
                  ),
                ] else ...[
                  HomeWidgetLivePreview(
                    config: config,
                    variant: _previewVariant,
                    balance: balance,
                    totalIncome: totalIncome,
                    totalExpense: totalExpense,
                    todayExpense: todayExpense,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ds.cardBackground.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ds.cardBorder.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      children: [
                        _StudioTabItem(
                          label: 'Tampilan',
                          icon: LucideIcons.palette,
                          selected: _tabIndex == 0,
                          onTap: () => setState(() => _tabIndex = 0),
                        ),
                        const SizedBox(width: 4),
                        _StudioTabItem(
                          label: 'Karakter',
                          icon: LucideIcons.cat,
                          selected: _tabIndex == 1,
                          onTap: () => setState(() => _tabIndex = 1),
                        ),
                        const SizedBox(width: 4),
                        _StudioTabItem(
                          label: 'Fungsi',
                          icon: LucideIcons.zap,
                          selected: _tabIndex == 2,
                          onTap: () => setState(() => _tabIndex = 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_tabIndex == 0)
                    WidgetAppearanceSection(
                      config: config,
                      onChanged: controller.update,
                      onApplyPreset: controller.applyPreset,
                      onFollowActiveTheme: () {
                        final themeState = ref.read(appThemeProvider);
                        controller.applyThemeColors(
                          backgroundColorValue: ds.cardBackground.toARGB32(),
                          textColorValue:
                              theme.colorScheme.onSurface.toARGB32(),
                          accentColorValue:
                              theme.colorScheme.primary.toARGB32(),
                          mascot: ds.mascotCharacter,
                          fontFamilyName: themeState.fontFamily.familyName,
                        );
                        showMihuuToast(
                          context,
                          'Warna & karakter mengikuti tema aktif',
                        );
                      },
                    )
                  else if (_tabIndex == 1)
                    WidgetCharacterSection(
                      config: config,
                      onChanged: controller.update,
                    )
                  else
                    WidgetFunctionSection(
                      config: config,
                      onChanged: controller.update,
                    ),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: MihuuButton(
                      label: 'Pasang Widget',
                      icon: LucideIcons.pin,
                      variant: MihuuButtonVariant.secondary,
                      onPressed: _pinWidget,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MihuuButton(
                      label: _saving ? 'Menyimpan...' : 'Terapkan',
                      icon: LucideIcons.check,
                      onPressed: _saving ? null : _saveAndSync,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _WidgetCatalogEntry {
  const _WidgetCatalogEntry({
    required this.title,
    required this.sizeLabel,
    required this.subtitle,
    required this.badge,
    required this.preview,
    required this.onTap,
  });

  final String title;
  final String sizeLabel;
  final String subtitle;
  final String badge;
  final Widget preview;
  final VoidCallback onTap;
}

class _WidgetGridCard extends StatelessWidget {
  const _WidgetGridCard({required this.entry});

  final _WidgetCatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: entry.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.75),
            width: ds.borderWidth,
          ),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1F2436),
                      Color(0xFF2D3550),
                      Color(0xFF1A2A34),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IgnorePointer(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: entry.preview,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.sizeLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              entry.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.badge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  LucideIcons.chevronRight,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioTabItem extends StatelessWidget {
  const _StudioTabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final fg = selected ? ds.onPrimarySafe : theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
