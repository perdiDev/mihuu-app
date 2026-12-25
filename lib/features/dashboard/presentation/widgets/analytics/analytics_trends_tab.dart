import 'package:material_ui/material_ui.dart';

import '../../../../transactions/domain/entities/transaction_entity.dart';
import '../../../domain/usecases/compute_spend_projection_usecase.dart';
import '../../../domain/usecases/generate_dashboard_insights_usecase.dart';
import '../calendar_heatmap_card.dart';
import '../daily_trend_scrub_chart.dart';
import '../day_of_week_bar_chart_card.dart';
import '../month_compare_card.dart';
import '../spend_projection_card.dart';
import '../weekday_weekend_card.dart';

/// Trends tab ("Tren"): answers "Where is my money going over time?".
class AnalyticsTrendsTab extends StatelessWidget {
  const AnalyticsTrendsTab({
    super.key,
    required this.scrollController,
    required this.anchorMonth,
    required this.isSingleMonth,
    required this.periodStart,
    required this.periodEndInclusive,
    required this.selectedCardId,
    required this.transactions,
    required this.hideAmount,
    required this.weekStartsOnMonday,
    this.projection,
  });

  final ScrollController scrollController;
  final DateTime anchorMonth;
  final bool isSingleMonth;
  final DateTime periodStart;
  final DateTime periodEndInclusive;
  final int? selectedCardId;
  final List<TransactionEntity> transactions;
  final bool hideAmount;
  final bool weekStartsOnMonday;
  final SpendProjection? projection;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey<String>('analytics_trends_scroll'),
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
      children: [
        DailyTrendScrubChart(
          year: anchorMonth.year,
          month: anchorMonth.month,
          startDate: isSingleMonth ? null : periodStart,
          endDate: isSingleMonth ? null : periodEndInclusive,
          transactions: transactions,
          hideAmount: hideAmount,
        ),
        if (projection != null) ...[
          const SizedBox(height: 16),
          SpendProjectionCard(
            projection: projection!,
            hideAmount: hideAmount,
          ),
        ],
        if (isSingleMonth) ...[
          const SizedBox(height: 16),
          CalendarHeatmapCard(
            year: anchorMonth.year,
            month: anchorMonth.month,
            transactions: transactions,
            weekStartsOnMonday: weekStartsOnMonday,
          ),
        ],
        const SizedBox(height: 16),
        MonthCompareCard(
          key: ValueKey<String>(
            '${anchorMonth.year}-${anchorMonth.month}-${selectedCardId ?? 'all'}',
          ),
          initialBaseMonth: anchorMonth,
          cardId: selectedCardId,
          hideAmount: hideAmount,
        ),
        const SizedBox(height: 16),
        DayOfWeekBarChartCard(
          transactions: transactions,
          hideAmount: hideAmount,
        ),
        const SizedBox(height: 16),
        WeekdayWeekendCard(
          summary: const GenerateDashboardInsightsUseCase()
              .computeWeekdayWeekend(transactions),
          hideAmount: hideAmount,
        ),
      ],
    );
  }
}
