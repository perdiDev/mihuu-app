enum SpecialDateKind {
  birthday('birthday', 'Ulang Tahun'),
  anniversary('anniversary', 'Anniversary'),
  graduation('graduation', 'Wisuda'),
  other('other', 'Tanggal Spesial');

  const SpecialDateKind(this.key, this.label);

  final String key;
  final String label;

  static SpecialDateKind fromKey(String? key) {
    return SpecialDateKind.values.firstWhere(
      (k) => k.key == key,
      orElse: () => SpecialDateKind.other,
    );
  }
}

class SpecialDateEntity {
  const SpecialDateEntity({
    required this.id,
    required this.title,
    required this.kind,
    required this.month,
    required this.day,
    required this.message,
    required this.isActive,
    required this.createdAt,
  });

  final int id;
  final String title;
  final SpecialDateKind kind;
  final int month;
  final int day;
  final String message;
  final bool isActive;
  final DateTime createdAt;

  bool matchesDate(DateTime date) {
    if (!isActive) return false;
    final effective = _safeDate(date.year, month, day);
    return date.month == effective.month && date.day == effective.day;
  }

  int daysUntil(DateTime from) {
    final today = DateTime(from.year, from.month, from.day);
    var next = _safeDate(from.year, month, day);
    if (next.isBefore(today)) {
      next = _safeDate(from.year + 1, month, day);
    }
    return next.difference(today).inDays;
  }

  DateTime _safeDate(int year, int m, int d) {
    final lastDay = DateTime(year, m + 1, 0).day;
    return DateTime(year, m, d > lastDay ? lastDay : d);
  }
}
