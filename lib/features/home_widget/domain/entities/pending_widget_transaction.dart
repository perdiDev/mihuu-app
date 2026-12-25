class PendingWidgetTransaction {
  const PendingWidgetTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.occurredAtUtc,
  });

  final String id;
  final String title;
  final int amount;
  final bool isIncome;
  final DateTime occurredAtUtc;

  static PendingWidgetTransaction? fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final title = (json['title'] as String?)?.trim();
    final amount = (json['amount'] as num?)?.toInt();
    if (id == null || id.isEmpty) return null;
    if (title == null || title.isEmpty) return null;
    if (amount == null || amount <= 0) return null;

    final rawDate = json['occurredAtUtc'];
    DateTime occurredAtUtc;
    if (rawDate is int) {
      occurredAtUtc = DateTime.fromMillisecondsSinceEpoch(rawDate, isUtc: true);
    } else if (rawDate is String) {
      occurredAtUtc = DateTime.tryParse(rawDate)?.toUtc() ?? DateTime.now().toUtc();
    } else {
      occurredAtUtc = DateTime.now().toUtc();
    }

    return PendingWidgetTransaction(
      id: id,
      title: title,
      amount: amount,
      isIncome: json['isIncome'] as bool? ?? false,
      occurredAtUtc: occurredAtUtc,
    );
  }
}
