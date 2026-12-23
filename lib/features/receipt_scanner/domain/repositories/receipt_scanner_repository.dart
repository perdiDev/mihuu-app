import '../entities/parsed_receipt.dart';

abstract interface class ReceiptScannerRepository {
  /// Launches the offline document scanner, runs on-device OCR, and parses
  /// the receipt. Returns `null` when the user cancels scanning.
  Future<ParsedReceipt?> scanReceipt();
}

class ReceiptScanFailure implements Exception {
  const ReceiptScanFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
