/// Lightweight local draft captured in 2 seconds at the cashier.
/// Stored as integer IDR (`amount`) and UTC timestamp (`createdAtUtc`).
class QuickDraftEntity {
  const QuickDraftEntity({
    required this.id,
    required this.amount,
    required this.createdAtUtc,
    this.note,
    this.imagePath,
  });

  final String id;
  final int amount;
  final DateTime createdAtUtc;
  final String? note;
  final String? imagePath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'createdAt': createdAtUtc.toIso8601String(),
        if (note != null && note!.isNotEmpty) 'note': note,
        if (imagePath != null && imagePath!.isNotEmpty) 'imagePath': imagePath,
      };

  factory QuickDraftEntity.fromJson(Map<String, dynamic> json) {
    return QuickDraftEntity(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      createdAtUtc:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
              DateTime.now().toUtc(),
      note: json['note'] as String?,
      imagePath: json['imagePath'] as String?,
    );
  }
}
