class OcrBoundingBox {
  const OcrBoundingBox({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => (bottom - top).abs();
  double get centerY => (top + bottom) / 2;
}

class OcrTextLine {
  const OcrTextLine({
    required this.text,
    required this.boundingBox,
  });

  final String text;
  final OcrBoundingBox boundingBox;
}
