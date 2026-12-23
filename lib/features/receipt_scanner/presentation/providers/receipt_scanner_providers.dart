import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/receipt_scanner_datasource.dart';
import '../../data/repositories/receipt_scanner_repository_impl.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';
import '../../domain/usecases/receipt_parser.dart';

part 'receipt_scanner_providers.g.dart';

@riverpod
ReceiptParser receiptParser(Ref ref) => const ReceiptParser();

@riverpod
ReceiptScannerDatasource receiptScannerDatasource(Ref ref) =>
    const ReceiptScannerDatasource();

@riverpod
ReceiptScannerRepository receiptScannerRepository(Ref ref) {
  return ReceiptScannerRepositoryImpl(
    datasource: ref.watch(receiptScannerDatasourceProvider),
    parser: ref.watch(receiptParserProvider),
  );
}
