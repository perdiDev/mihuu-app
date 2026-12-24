enum CoolingOffStatus {
  waiting('waiting'),
  resisted('resisted'),
  bought('bought');

  const CoolingOffStatus(this.storageKey);
  final String storageKey;

  static CoolingOffStatus fromKey(String key) {
    for (final s in values) {
      if (s.storageKey == key) return s;
    }
    return CoolingOffStatus.waiting;
  }
}

class CoolingOffItemEntity {
  const CoolingOffItemEntity({
    required this.id,
    required this.name,
    required this.price,
    this.note,
    required this.durationHours,
    required this.status,
    required this.startedAt,
    required this.endsAt,
    this.resolvedAt,
  });

  final int id;
  final String name;
  final int price;
  final String? note;
  final int durationHours;
  final CoolingOffStatus status;
  final DateTime startedAt;
  final DateTime endsAt;
  final DateTime? resolvedAt;

  Duration remainingAt(DateTime nowUtc) {
    final diff = endsAt.difference(nowUtc);
    return diff.isNegative ? Duration.zero : diff;
  }

  bool isReadyAt(DateTime nowUtc) =>
      status == CoolingOffStatus.waiting && !nowUtc.isBefore(endsAt);
}
