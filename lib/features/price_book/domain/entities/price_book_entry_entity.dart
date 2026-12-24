enum PriceTrend {
  up('Naik'),
  down('Turun'),
  steady('Tetap');

  const PriceTrend(this.label);

  final String label;
}

class PriceBookEntryEntity {
  const PriceBookEntryEntity({
    required this.id,
    required this.itemName,
    required this.storeName,
    required this.price,
    this.unitLabel,
    required this.recordedAt,
    this.note,
  });

  final int id;
  final String itemName;
  final String storeName;
  final int price;
  final String? unitLabel;
  final DateTime recordedAt;
  final String? note;
}

class PriceBookItemSummary {
  const PriceBookItemSummary({
    required this.itemName,
    required this.latest,
    required this.cheapest,
    required this.highestPrice,
    required this.trend,
    required this.entries,
  });

  final String itemName;
  final PriceBookEntryEntity latest;
  final PriceBookEntryEntity cheapest;
  final int highestPrice;
  final PriceTrend trend;
  final List<PriceBookEntryEntity> entries;

  static List<PriceBookItemSummary> groupEntries(
    List<PriceBookEntryEntity> entries,
  ) {
    final grouped = <String, List<PriceBookEntryEntity>>{};
    for (final entry in entries) {
      final key = entry.itemName.trim().toLowerCase();
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    final summaries = <PriceBookItemSummary>[];
    for (final list in grouped.values) {
      list.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      final latest = list.first;
      var cheapest = list.first;
      var highest = list.first.price;
      for (final item in list) {
        if (item.price < cheapest.price) cheapest = item;
        if (item.price > highest) highest = item.price;
      }

      var trend = PriceTrend.steady;
      if (list.length >= 2) {
        final previous = list[1];
        if (latest.price > previous.price) {
          trend = PriceTrend.up;
        } else if (latest.price < previous.price) {
          trend = PriceTrend.down;
        }
      }

      summaries.add(
        PriceBookItemSummary(
          itemName: latest.itemName,
          latest: latest,
          cheapest: cheapest,
          highestPrice: highest,
          trend: trend,
          entries: list,
        ),
      );
    }

    summaries.sort((a, b) => b.latest.recordedAt.compareTo(a.latest.recordedAt));
    return summaries;
  }
}
