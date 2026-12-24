/// Pure-Dart quality check result for a receipt image before OCR processing.
class ReceiptQualityReport {
  const ReceiptQualityReport({
    required this.isTooDark,
    required this.isTooBlurry,
    required this.warningMessage,
  });

  final bool isTooDark;
  final bool isTooBlurry;
  final String? warningMessage;

  bool get hasIssue => isTooDark || isTooBlurry;
}

/// Evaluates grayscale/luma samples (0..255) for brightness and edge sharpness.
///
/// Pure Dart so it can be unit-tested without a camera or native plugin.
ReceiptQualityReport evaluateReceiptLumaSamples(
  List<int> lumaSamples, {
  int darkThreshold = 58,
  double blurVarianceThreshold = 140.0,
}) {
  if (lumaSamples.isEmpty) {
    return const ReceiptQualityReport(
      isTooDark: false,
      isTooBlurry: false,
      warningMessage: null,
    );
  }

  var sum = 0;
  for (final v in lumaSamples) {
    sum += v.clamp(0, 255);
  }
  final mean = sum / lumaSamples.length;

  var sqDiffSum = 0.0;
  for (final v in lumaSamples) {
    final diff = v.clamp(0, 255) - mean;
    sqDiffSum += diff * diff;
  }
  final variance = sqDiffSum / lumaSamples.length;

  final isTooDark = mean < darkThreshold;
  final isTooBlurry = variance < blurVarianceThreshold;

  String? warning;
  if (isTooDark && isTooBlurry) {
    warning =
        'Foto tampak terlalu gelap dan buram. Nyalakan Senter & tahan tangan sebentar ya.';
  } else if (isTooDark) {
    warning =
        'Foto tampak terlalu gelap. Coba nyalakan Senter atau cari cahaya lebih terang.';
  } else if (isTooBlurry) {
    warning =
        'Foto tampak kurang fokus/buram. Pastikan kamera stabil lalu foto ulang ya.';
  }

  return ReceiptQualityReport(
    isTooDark: isTooDark,
    isTooBlurry: isTooBlurry,
    warningMessage: warning,
  );
}
