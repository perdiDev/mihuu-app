import 'dart:io';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/repositories/transaction_repository.dart';

/// Captures or imports a single image offline and persists a local copy inside
/// the application documents directory so it survives cache eviction.
class TransactionImageDataSource {
  const TransactionImageDataSource();

  Future<String?> pickAndPersistImage({bool isEn = false}) async {
    final ScanResult? result;
    try {
      result = await CunningDocumentScanner.scanDocuments(
        noOfPages: 1,
        scannerSource: ScannerSource.cameraAndGallery,
      );
    } on Exception catch (e) {
      throw TransactionFailure(
        isEn
            ? 'Camera or gallery could not be opened ($e). Please try again.'
            : 'Kamera atau galeri tidak bisa dibuka ($e). Coba lagi ya.',
      );
    }

    if (result == null || result.images.isEmpty) {
      return null;
    }

    final sourceFile = File(result.images.first);
    if (!await sourceFile.exists()) {
      throw TransactionFailure(
        isEn ? 'Image file not found.' : 'File gambar tidak ditemukan.',
      );
    }

    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${docsDir.path}/transaction_images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final extension = _extractExtension(sourceFile.path);
      final targetPath =
          '${imagesDir.path}/tx_${DateTime.now().microsecondsSinceEpoch}$extension';
      final copied = await sourceFile.copy(targetPath);
      return copied.path;
    } on Exception catch (_) {
      throw TransactionFailure(
        isEn
            ? 'Failed to save image to device. Please try again.'
            : 'Gagal menyimpan gambar ke perangkat. Coba lagi ya.',
      );
    }
  }

  String _extractExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == path.length - 1) return '.jpg';
    final ext = path.substring(dotIndex).toLowerCase();
    if (ext.length > 5) return '.jpg';
    return ext;
  }
}
