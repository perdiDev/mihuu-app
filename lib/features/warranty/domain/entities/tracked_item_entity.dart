enum TrackedItemKind {
  warranty('warranty', 'Garansi'),
  restock('restock', 'Masa Pakai / Restock');

  const TrackedItemKind(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static TrackedItemKind fromKey(String key) {
    for (final v in TrackedItemKind.values) {
      if (v.storageKey == key) return v;
    }
    return TrackedItemKind.warranty;
  }
}

class TrackedItemEntity {
  const TrackedItemEntity({
    required this.id,
    this.transactionId,
    required this.name,
    required this.kind,
    required this.purchaseDate,
    required this.expiryDate,
    this.imagePath,
    this.note,
    required this.isArchived,
    required this.createdAt,
  });

  final int id;
  final int? transactionId;
  final String name;
  final TrackedItemKind kind;
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final String? imagePath;
  final String? note;
  final bool isArchived;
  final DateTime createdAt;

  int daysLeft([DateTime? now]) {
    final ref = (now ?? DateTime.now()).toLocal();
    final exp = expiryDate.toLocal();
    final start = DateTime(ref.year, ref.month, ref.day);
    final end = DateTime(exp.year, exp.month, exp.day);
    return end.difference(start).inDays;
  }

  bool isExpiringSoon([DateTime? now]) {
    final d = daysLeft(now);
    return d >= 0 && d <= (kind == TrackedItemKind.warranty ? 30 : 7);
  }

  bool isExpired([DateTime? now]) => daysLeft(now) < 0;
}
