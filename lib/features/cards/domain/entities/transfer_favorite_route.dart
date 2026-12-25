class TransferFavoriteRoute {
  const TransferFavoriteRoute({
    required this.id,
    required this.fromCardId,
    required this.toCardId,
    this.defaultAdminFee = 0,
    this.label,
  });

  final String id;
  final int fromCardId;
  final int toCardId;
  final int defaultAdminFee;
  final String? label;

  Map<String, Object?> toJson() => {
        'id': id,
        'fromCardId': fromCardId,
        'toCardId': toCardId,
        'defaultAdminFee': defaultAdminFee,
        if (label != null) 'label': label,
      };

  static TransferFavoriteRoute? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = raw['id'];
    final fromCardId = raw['fromCardId'];
    final toCardId = raw['toCardId'];
    if (id is! String || fromCardId is! int || toCardId is! int) return null;
    final fee = raw['defaultAdminFee'];
    final label = raw['label'];
    return TransferFavoriteRoute(
      id: id,
      fromCardId: fromCardId,
      toCardId: toCardId,
      defaultAdminFee: fee is int && fee >= 0 ? fee : 0,
      label: label is String ? label : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransferFavoriteRoute &&
        other.id == id &&
        other.fromCardId == fromCardId &&
        other.toCardId == toCardId &&
        other.defaultAdminFee == defaultAdminFee &&
        other.label == label;
  }

  @override
  int get hashCode =>
      Object.hash(id, fromCardId, toCardId, defaultAdminFee, label);
}
