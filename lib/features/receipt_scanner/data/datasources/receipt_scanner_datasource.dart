import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../domain/entities/ocr_text_block.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';

class ReceiptScannerDatasource {
  const ReceiptScannerDatasource();

  Future<List<OcrTextLine>?> scanAndRecognize() async {
    final List<String>? pictures;
    try {
      pictures = await CunningDocumentScanner.getPictures(
        noOfPages: 1,
        isGalleryImportAllowed: true,
      );
    } on Exception catch (e) {
      throw ReceiptScanFailure(
        'Kamera tidak bisa dibuka saat ini ($e). Coba lagi ya.',
      );
    }

    if (pictures == null || pictures.isEmpty) {
      return null;
    }

    return recognizeFile(pictures.first);
  }

  Future<List<OcrTextLine>> recognizeFile(String filePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(filePath);
      final recognized = await recognizer.processImage(inputImage);

      final result = <OcrTextLine>[];
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          final box = line.boundingBox;
          result.add(
            OcrTextLine(
              text: line.text,
              boundingBox: OcrBoundingBox(
                left: box.left.toDouble(),
                top: box.top.toDouble(),
                right: box.right.toDouble(),
                bottom: box.bottom.toDouble(),
              ),
            ),
          );
        }
      }
      return result;
    } on Exception catch (e) {
      throw ReceiptScanFailure(
        'Teks struk gagal dibaca ($e). Coba foto ulang di tempat yang terang.',
      );
    } finally {
      await recognizer.close();
    }
  }
}
