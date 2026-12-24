import '../../domain/entities/parsed_receipt.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';
import '../../domain/usecases/receipt_parser.dart';
import '../datasources/receipt_scanner_datasource.dart';

class ReceiptScannerRepositoryImpl implements ReceiptScannerRepository {
  const ReceiptScannerRepositoryImpl({
    required this.datasource,
    required this.parser,
  });

  final ReceiptScannerDatasource datasource;
  final ReceiptParser parser;

  @override
  Future<ParsedReceipt?> scanReceipt() async {
    final lines = await datasource.scanAndRecognize();
    if (lines == null) return null;
    return parser.parse(lines);
  }

  @override
  Future<ParsedReceipt> scanImageFile(String imagePath) async {
    final lines = await datasource.recognizeFile(imagePath);
    return parser.parse(lines);
  }
}
