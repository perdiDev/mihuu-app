---
trigger: model_decision
description: Read when implementing or debugging offline receipt scanning, ML Kit OCR parsing, Rupiah extraction, or receipt total verification.
---

# Offline Receipt OCR Pipeline Rules

## End-to-End Offline Flow
1. **Capture & Perspective Crop:** Acquire cleaned receipt image path(s) via `cunning_document_scanner`. Handle user cancellation gracefully without throwing unhandled errors.
2. **On-Device OCR:** Run `TextRecognizer(script: TextRecognitionScript.latin)` from `google_mlkit_text_recognition` on `InputImage.fromFilePath(path)`. Always call `await recognizer.close()` in a `try/finally` block to prevent native memory leaks.
3. **Domain Decoupling:** Immediately convert ML Kit `RecognizedText` blocks/lines/elements into pure Dart OCR line/token models (text + `left`, `top`, `right`, `bottom` coordinates) inside `data/datasources/`. All spatial parsing and math verification live in pure Dart (`domain/`).

## Spatial Reconstruction (`boundingBox`)
- Do **not** parse `recognizedText.text` as a flat newline string alone—receipts split item names (left) and prices (right) across separate ML Kit text blocks.
- Reconstruct visual rows using `boundingBox`:
  - Group `TextLine` (or `TextElement`) items whose vertical center `yCenter = (top + bottom) / 2` falls within a dynamic tolerance (e.g., `0.5 * medianLineHeight`).
  - Sort rows top-to-bottom by `yCenter`, and sort elements within each row left-to-right by `left`.
- Identify columns spatially: right-aligned numeric tokens on a row are price candidates; left-side text is the item label or summary keyword (`SUBTOTAL`, `DISKON`, `PPN`, `TAX`, `SERVICE`, `TOTAL`, `TUNAI`, `KEMBALI`).

## Indonesian Rupiah Normalization
- Normalize numeric price tokens strictly in pure Dart:
  - Strip currency prefixes (`Rp`, `IDR`, `Rp.`) and surrounding whitespace.
  - Handle Indonesian thousands separator `.` and optional trailing decimals `,00` or `.00` (strip zero-cent fractional suffixes; never parse as `double`).
  - Apply conservative OCR typo correction **only** inside detected price/quantity tokens (e.g., `O`/`o` -> `0`, `l`/`I` -> `1`, `S` -> `5` when flanked by digits).
  - Output parsed money strictly as `int` (whole Rupiah).

## Deterministic Total Verification
- Never trust a single OCR number blindly. Compute in Dart:
  - `itemsSum = sum(item.lineTotal)`
  - `expectedTotal = itemsSum - discount + tax + serviceCharge`
- Compare `expectedTotal` against the OCR-detected `grandTotal`:
  - Mark receipt draft with verification status (`matched`, `mismatch`, or `incomplete`) and exact integer delta (`delta = grandTotal - expectedTotal`).
  - Always present parsed items and any mismatch delta to the user in a review screen before saving to Drift.
- Unit-test parser and verifier using pure Dart fixture coordinates (no device/camera required).
