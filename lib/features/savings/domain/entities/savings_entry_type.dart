/// Classifies the direction of a row stored in `savings_entries`.
///
/// Kept as a pure-Dart enum so both the Drift schema and the domain layer share
/// one source of truth without pulling Flutter or Drift into `domain/`.
enum SavingsEntryType {
  /// Money set aside into a savings goal (optionally from a wallet).
  deposit,

  /// Money withdrawn from a savings goal (optionally back to a wallet).
  withdraw,

  /// Manual balance correction that does not move wallet funds.
  adjustment,
}
