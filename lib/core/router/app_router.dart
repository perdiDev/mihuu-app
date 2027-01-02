import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme_provider.dart';
import '../widgets/mihuu_ui.dart';
import 'bottom_nav_config.dart';
import 'bottom_nav_icon_helper.dart';
import 'bottom_nav_visibility_provider.dart';
import 'shell_retap_provider.dart';
import '../../features/account_vault/presentation/screens/account_vault_screen.dart';
import '../../features/arisan/presentation/screens/arisan_screen.dart';
import '../../features/backup/presentation/screens/backup_screen.dart';
import '../../features/budget/presentation/screens/budget_detail_screen.dart';
import '../../features/budget/presentation/screens/budget_form_screen.dart';
import '../../features/budget/presentation/screens/budget_screen.dart';
import '../../features/cards/presentation/screens/cards_screen.dart';
import '../../features/cash_counter/presentation/screens/cash_counter_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/cooling_off/presentation/screens/cooling_off_screen.dart';
import '../../features/dashboard/presentation/screens/analytics_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/mihuu_wrapped_screen.dart';
import '../../features/debts/presentation/screens/debt_detail_screen.dart';
import '../../features/debts/presentation/screens/debts_screen.dart';
import '../../features/debts/presentation/screens/paylater_detail_screen.dart';
import '../../features/decision_helper/presentation/screens/decision_helper_screen.dart';
import '../../features/gamification/presentation/screens/badges_screen.dart';
import '../../features/gamification/presentation/screens/reward_vouchers_screen.dart';
import '../../features/home_widget/presentation/screens/home_widget_studio_screen.dart';
import '../../features/merchants/presentation/screens/top_merchants_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_story_screen.dart';
import '../../features/price_book/presentation/screens/price_book_screen.dart';
import '../../features/promo_calculator/presentation/screens/promo_calculator_screen.dart';
import '../../features/quick_inbox/presentation/screens/quick_inbox_screen.dart';
import '../../features/receipt_scanner/presentation/screens/multi_receipt_stack_screen.dart';
import '../../features/receipt_scanner/presentation/screens/receipt_viewfinder_screen.dart';
import '../../features/reconcile/presentation/screens/reconcile_screen.dart';
import '../../features/recurring/presentation/screens/recurring_screen.dart';
import '../../features/savings/presentation/screens/date_jar_screen.dart';
import '../../features/savings/presentation/screens/savings_screen.dart';
import '../../features/security/presentation/screens/privacy_lock_screen.dart';
import '../../features/settings/presentation/screens/app_icon_screen.dart';
import '../../features/settings/presentation/screens/dashboard_customizer_screen.dart';
import '../../features/settings/presentation/screens/error_log_screen.dart';
import '../../features/settings/presentation/screens/feature_hub_screen.dart';
import '../../features/settings/presentation/screens/gesture_cheat_sheet_screen.dart';
import '../../features/settings/presentation/screens/feedback_customizer_screen.dart';
import '../../features/settings/presentation/screens/navbar_customizer_screen.dart';
import '../../features/settings/presentation/screens/notification_health_screen.dart';
import '../../features/settings/presentation/screens/settings_about_screen.dart';
import '../../features/settings/presentation/screens/settings_accessibility_screen.dart';
import '../../features/settings/presentation/screens/settings_appearance_screen.dart';
import '../../features/settings/presentation/screens/settings_data_screen.dart';
import '../../features/settings/presentation/screens/settings_general_screen.dart';
import '../../features/settings/presentation/screens/settings_reminders_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/settings_system_screen.dart';
import '../../features/settings/presentation/providers/user_profile_provider.dart';
import '../../features/settings/presentation/screens/theme_studio_screen.dart';
import '../../features/shopping_list/presentation/screens/shopping_list_screen.dart';
import '../../features/special_dates/presentation/screens/special_dates_screen.dart';
import '../../features/statement_import/presentation/screens/statement_import_screen.dart';
import '../../features/storage_cleaner/presentation/screens/storage_cleaner_screen.dart';
import '../../features/subscriptions/presentation/screens/subscriptions_screen.dart';
import '../../features/tags/presentation/screens/tag_summary_screen.dart';
import '../../features/templates/presentation/screens/templates_screen.dart';
import '../../features/time_capsule/presentation/screens/time_capsule_screen.dart';
import '../../features/tips/presentation/screens/financial_tips_screen.dart';
import '../../features/transactions/presentation/screens/transactions_history_screen.dart';
import '../../features/transactions/presentation/screens/trash_screen.dart';
import '../../features/warranty/presentation/screens/tracked_items_screen.dart';
import '../../features/weekly_report/domain/weekly_report_calculator.dart';
import '../../features/weekly_report/presentation/providers/weekly_report_reminder_provider.dart';
import '../../features/weekly_report/presentation/screens/report_notifications_screen.dart';
import '../../features/weekly_report/presentation/screens/weekly_report_screen.dart';
import '../../features/worth_it/presentation/screens/worth_it_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/beranda',
  routes: [
    GoRoute(
      path: '/dashboard',
      redirect: (context, state) => '/analytics',
    ),
    GoRoute(
      path: '/riwayat',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TransactionsHistoryScreen(),
    ),
    GoRoute(
      path: '/kategori',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: '/kartu',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const CardsScreen(),
    ),
    GoRoute(
      path: '/tabungan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const SavingsScreen(),
    ),
    GoRoute(
      path: '/utang-piutang',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const DebtsScreen(),
    ),
    GoRoute(
      path: '/utang-piutang-detail',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final debtId =
            int.tryParse(state.uri.queryParameters['debtId'] ?? '') ?? 0;
        return DebtDetailScreen(debtId: debtId);
      },
    ),
    GoRoute(
      path: '/paylater-detail',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final cardId =
            int.tryParse(state.uri.queryParameters['cardId'] ?? '') ?? 0;
        return PaylaterDetailScreen(cardId: cardId);
      },
    ),
    GoRoute(
      path: '/berulang',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const RecurringScreen(),
    ),
    GoRoute(
      path: '/template',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TemplatesScreen(),
    ),
    GoRoute(
      path: '/lencana',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const BadgesScreen(),
    ),
    GoRoute(
      path: '/kupon',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const RewardVouchersScreen(),
    ),
    GoRoute(
      path: '/wrapped',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final monthParam = state.uri.queryParameters['month'];
        final targetMonth =
            monthParam == null ? null : parseMonthlyWrappedKey(monthParam);
        return MihuuWrappedScreen(targetMonth: targetMonth);
      },
    ),
    GoRoute(
      path: '/tahan-beli',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const CoolingOffScreen(),
    ),
    GoRoute(
      path: '/garansi',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TrackedItemsScreen(),
    ),
    GoRoute(
      path: '/coin-flip',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const DecisionHelperScreen(),
    ),
    GoRoute(
      path: '/date-jar',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const DateJarScreen(),
    ),
    GoRoute(
      path: '/tanggal-spesial',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const SpecialDatesScreen(),
    ),
    GoRoute(
      path: '/kapsul-waktu',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TimeCapsuleScreen(),
    ),
    GoRoute(
      path: '/worth-it',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const WorthItScreen(),
    ),
    GoRoute(
      path: '/langganan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const SubscriptionsScreen(),
    ),
    GoRoute(
      path: '/cek-selisih',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final initialCardId = state.extra is int ? state.extra as int : null;
        return ReconcileScreen(initialCardId: initialCardId);
      },
    ),
    GoRoute(
      path: '/kalkulator-promo',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const PromoCalculatorScreen(),
    ),
    GoRoute(
      path: '/buku-harga',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const PriceBookScreen(),
    ),
    GoRoute(
      path: '/daftar-belanja',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const ShoppingListScreen(),
    ),
    GoRoute(
      path: '/tag',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TagSummaryScreen(),
    ),
    GoRoute(
      path: '/tips',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const FinancialTipsScreen(),
    ),
    GoRoute(
      path: '/notifikasi-laporan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const ReportNotificationsScreen(),
    ),
    GoRoute(
      path: '/rapor-mingguan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final dateParam = state.uri.queryParameters['date'];
        final targetDate = dateParam == null
            ? null
            : WeeklyReportCalculator.parseReportWindowKey(dateParam);
        return WeeklyReportScreen(targetDate: targetDate);
      },
    ),
    GoRoute(
      path: '/sampah',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TrashScreen(),
    ),
    GoRoute(
      path: '/top-merchant',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TopMerchantsScreen(),
    ),
    GoRoute(
      path: '/impor-mutasi',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const StatementImportScreen(),
    ),
    GoRoute(
      path: '/hitung-uang',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const CashCounterScreen(),
    ),
    GoRoute(
      path: '/arisan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const ArisanScreen(),
    ),
    GoRoute(
      path: '/brankas',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const AccountVaultScreen(),
    ),
    GoRoute(
      path: '/penyimpanan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const StorageCleanerScreen(),
    ),
    GoRoute(
      path: '/welcome-story',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const WelcomeStoryScreen(),
    ),
    GoRoute(
      path: '/antrean',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const QuickInboxScreen(),
    ),
    GoRoute(
      path: '/scan-struk',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const ReceiptViewfinderScreen(),
    ),
    GoRoute(
      path: '/scan-struk-banyak',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const MultiReceiptStackScreen(),
    ),
    GoRoute(
      path: '/fitur',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const FeatureHubScreen(),
    ),
    GoRoute(
      path: '/budget-form',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final args =
            state.extra is BudgetFormRouteArgs ? state.extra as BudgetFormRouteArgs : null;
        return BudgetFormScreen(
          existing: args?.existing,
        );
      },
    ),
    GoRoute(
      path: '/budget-detail',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final budgetId =
            int.tryParse(state.uri.queryParameters['budgetId'] ?? '') ?? 0;
        return BudgetDetailScreen(
          budgetId: budgetId,
        );
      },
    ),
    GoRoute(
      path: '/pengaturan-modal',
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        child: const SettingsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final offset = Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(curved);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: offset,
              child: child,
            ),
          );
        },
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _MihuuShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        // Canonical branch order MUST match BottomNavConfig.canonicalOrder.
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/beranda',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/riwayat',
              builder: (context, state) =>
                  const TransactionsHistoryScreen(isShellTab: true),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/budget',
              builder: (context, state) => const BudgetScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/analytics',
              builder: (context, state) => const AnalyticsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/pengaturan',
              builder: (context, state) => const SettingsScreen(),
              routes: [
                GoRoute(
                  path: 'tema',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const ThemeStudioScreen(),
                ),
                GoRoute(
                  path: 'widget',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const HomeWidgetStudioScreen(),
                ),
                GoRoute(
                  path: 'backup',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const BackupScreen(),
                ),
                GoRoute(
                  path: 'privasi',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const PrivacyLockScreen(),
                ),
                GoRoute(
                  path: 'ikon',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const AppIconScreen(),
                ),
                GoRoute(
                  path: 'beranda',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const DashboardCustomizerScreen(),
                ),
                GoRoute(
                  path: 'navbar',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const NavbarCustomizerScreen(),
                ),
                GoRoute(
                  path: 'feedback',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const FeedbackCustomizerScreen(),
                ),
                GoRoute(
                  path: 'gestur',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const GestureCheatSheetScreen(),
                ),
                GoRoute(
                  path: 'log-error',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const ErrorLogScreen(),
                ),
                GoRoute(
                  path: 'cek-izin',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const NotificationHealthScreen(),
                ),
                GoRoute(
                  path: 'umum',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const SettingsGeneralScreen(),
                ),
                GoRoute(
                  path: 'tampilan',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const SettingsAppearanceScreen(),
                ),
                GoRoute(
                  path: 'kenyamanan',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const SettingsAccessibilityScreen(),
                ),
                GoRoute(
                  path: 'pengingat',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const SettingsRemindersScreen(),
                ),
                GoRoute(
                  path: 'kategori-data',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const SettingsDataScreen(),
                ),
                GoRoute(
                  path: 'sistem',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const SettingsSystemScreen(),
                ),
                GoRoute(
                  path: 'tentang',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const SettingsAboutScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/kartu',
              builder: (context, state) => const CardsScreen(isShellTab: true),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/tabungan',
              builder: (context, state) =>
                  const SavingsScreen(isShellTab: true),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/langganan',
              builder: (context, state) =>
                  const SubscriptionsScreen(isShellTab: true),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/daftar-belanja',
              builder: (context, state) =>
                  const ShoppingListScreen(isShellTab: true),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/antrean',
              builder: (context, state) =>
                  const QuickInboxScreen(isShellTab: true),
            ),
          ],
        ),
      ],
    ),
  ],
);

class _MihuuShellScaffold extends ConsumerStatefulWidget {
  const _MihuuShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_MihuuShellScaffold> createState() =>
      _MihuuShellScaffoldState();
}

class _MihuuShellScaffoldState extends ConsumerState<_MihuuShellScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tabController;
  late final Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int? _lastBranchIndex;
  int _lastVisualIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _tabController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = const AlwaysStoppedAnimation<Offset>(Offset.zero);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _triggerTabTransition(int newBranchIndex, int newVisualIndex) {
    if (_lastBranchIndex == null) {
      _lastBranchIndex = newBranchIndex;
      _lastVisualIndex = newVisualIndex;
      return;
    }
    if (_lastBranchIndex == newBranchIndex) return;

    final direction = newVisualIndex >= _lastVisualIndex ? 1.0 : -1.0;
    _lastBranchIndex = newBranchIndex;
    _lastVisualIndex = newVisualIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(bottomNavVisibleProvider.notifier).show();
      }
    });

    _slideAnimation = Tween<Offset>(
      begin: Offset(0.03 * direction, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _tabController,
        curve: Curves.easeOutCubic,
      ),
    );
    _tabController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final showNavLabels = ref.watch(
      appThemeProvider.select((state) => state.showNavLabels),
    );
    final configuredIds = ref.watch(
      userProfileProvider.select((state) => state.bottomNavItemIds),
    );
    final language = ref.watch(
      userProfileProvider.select((state) => state.language),
    );
    final strings = AppStrings.of(language);
    final hasUnseenWeeklyReport = ref.watch(
      weeklyReportReminderProvider.select((s) => s.hasUnseenReport),
    );
    final navVisible = ref.watch(bottomNavVisibleProvider);

    final activeTabs = BottomNavConfig.normalizeIds(configuredIds)
        .map(BottomNavTabId.fromStorageKey)
        .whereType<BottomNavTabId>()
        .toList(growable: false);

    final navItems = [
      for (final tabId in activeTabs)
        MihuuNavItem(
          label: strings.tabLabel(tabId.name),
          icon: iconForBottomNavTab(tabId),
          activeIcon: iconForBottomNavTab(tabId),
          hasReminder: tabId == BottomNavTabId.dashboard &&
              hasUnseenWeeklyReport,
        ),
    ];

    final currentBranchIndex = navigationShell.currentIndex;
    final currentTabId = (currentBranchIndex >= 0 &&
            currentBranchIndex < BottomNavConfig.canonicalOrder.length)
        ? BottomNavConfig.canonicalOrder[currentBranchIndex]
        : BottomNavTabId.beranda;
    final visualIndex = activeTabs.indexOf(currentTabId);
    final effectiveVisualIndex = visualIndex < 0 ? 0 : visualIndex;
    _triggerTabTransition(currentBranchIndex, effectiveVisualIndex);

    final isOnSettingsWithoutNav = currentTabId == BottomNavTabId.pengaturan &&
        !activeTabs.contains(BottomNavTabId.pengaturan);
    final effectiveNavVisible = navVisible && !isOnSettingsWithoutNav;

    return Scaffold(
      extendBody: true,
      body: AnimatedBuilder(
        animation: _tabController,
        child: navigationShell,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: child,
            ),
          );
        },
      ),
      bottomNavigationBar: AnimatedSlide(
        offset: effectiveNavVisible ? Offset.zero : const Offset(0, 1.35),
        duration: MihuuDynamicFabPosition.animationDuration,
        curve: MihuuDynamicFabPosition.animationCurve,
        child: AnimatedOpacity(
          opacity: effectiveNavVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: IgnorePointer(
            ignoring: !effectiveNavVisible,
            child: MihuuBottomNav(
              currentIndex: effectiveVisualIndex,
              items: navItems,
              showLabels: showNavLabels,
              onTap: (index) {
                ref.read(bottomNavVisibleProvider.notifier).show();
                final targetTab = activeTabs[index];
                final targetBranch = BottomNavConfig.branchIndexOf(targetTab);
                final isCurrent = targetBranch == navigationShell.currentIndex;
                if (isCurrent) {
                  ref
                      .read(shellTabRetapProvider.notifier)
                      .notifyRetap(targetTab);
                }
                navigationShell.goBranch(
                  targetBranch,
                  initialLocation: isCurrent,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
