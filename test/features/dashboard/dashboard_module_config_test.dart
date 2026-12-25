import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_module_config.dart';

void main() {
  group('DashboardModules.defaultCardOrder', () {
    test('places balance card first and includes every known card once', () {
      const order = DashboardModules.defaultCardOrder;
      final knownIds = DashboardModules.allCards.map((c) => c.id).toSet();

      expect(order.first, DashboardModules.cardBalance);
      expect(order.length, knownIds.length);
      expect(order.toSet(), knownIds);
    });

    test('places recent transactions ahead of secondary modules', () {
      const order = DashboardModules.defaultCardOrder;
      final recentIdx = order.indexOf(DashboardModules.cardRecentTx);
      final streakIdx = order.indexOf(DashboardModules.cardStreakBar);
      final cardsStripIdx = order.indexOf(DashboardModules.cardCardsStrip);

      expect(recentIdx, lessThan(streakIdx));
      expect(recentIdx, lessThan(cardsStripIdx));
    });
  });
}
