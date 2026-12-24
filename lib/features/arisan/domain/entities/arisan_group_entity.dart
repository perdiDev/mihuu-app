class ArisanGroupEntity {
  const ArisanGroupEntity({
    required this.id,
    required this.name,
    required this.contributionAmount,
    required this.memberCount,
    required this.paidCycles,
    required this.totalCycles,
    required this.dueDay,
    required this.hasReceivedTurn,
    this.receivedAt,
    this.notes,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int contributionAmount;
  final int memberCount;
  final int paidCycles;
  final int totalCycles;
  final int dueDay;
  final bool hasReceivedTurn;
  final DateTime? receivedAt;
  final String? notes;
  final DateTime createdAt;

  /// Total money user has contributed so far.
  int get totalContributed => paidCycles * contributionAmount;

  /// Estimated pot size per turn.
  int get potAmount => memberCount * contributionAmount;

  /// Remaining cycles before completion.
  int get remainingCycles => (totalCycles - paidCycles).clamp(0, totalCycles);

  /// Progress fraction in 0.0..1.0.
  double get progress =>
      totalCycles <= 0 ? 0.0 : (paidCycles / totalCycles).clamp(0.0, 1.0);

  bool get isCompleted => paidCycles >= totalCycles;
}
