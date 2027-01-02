/// Classifies the semantic role of a row stored in `transactions`.
///
/// Kept as a pure-Dart enum so both the Drift schema and the domain layer share
/// one source of truth without pulling Flutter or Drift into `domain/`.
enum TransactionNature {
  /// Standard user-recorded income or expense.
  regular,

  /// Outgoing or incoming leg of a wallet-to-wallet transfer.
  walletTransfer,

  /// Admin fee attached to a [walletTransfer] via `parentTransferGroupId`.
  transferFee,

  /// Outgoing or incoming leg of a PayLater bill or installment payment.
  paylaterPayment,

  /// Interest or installment fee attached to a [paylaterPayment].
  paylaterInterest,

  /// Late fee attached to a [paylaterPayment].
  paylaterLateFee,

  /// Internal movement between a wallet and a savings goal.
  savingsTransfer,

  /// Internal movement between a wallet and a debt/receivable record.
  debtTransfer,
}

extension TransactionNatureX on TransactionNature {
  /// True when an expense row with this nature counts toward spending analytics.
  bool get countsAsSpending =>
      this == TransactionNature.regular ||
      this == TransactionNature.transferFee ||
      this == TransactionNature.paylaterInterest ||
      this == TransactionNature.paylaterLateFee;

  /// True when an income row with this nature counts toward income analytics.
  bool get countsAsIncome => this == TransactionNature.regular;

  /// True when this row counts toward budget realization.
  bool get affectsBudget => countsAsSpending;

  /// True when this row represents a neutral internal movement of principal
  /// rather than net income or spending.
  bool get isTransferMovement =>
      this == TransactionNature.walletTransfer ||
      this == TransactionNature.paylaterPayment ||
      this == TransactionNature.savingsTransfer ||
      this == TransactionNature.debtTransfer;

  /// True when generic transaction edit/delete flows must refuse direct changes
  /// because another domain table owns the lifecycle.
  bool get isSystemLocked =>
      this == TransactionNature.paylaterPayment ||
      this == TransactionNature.paylaterInterest ||
      this == TransactionNature.paylaterLateFee ||
      this == TransactionNature.savingsTransfer ||
      this == TransactionNature.debtTransfer;
}
