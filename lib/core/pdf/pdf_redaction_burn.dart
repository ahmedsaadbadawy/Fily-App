import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/pdf_models.dart';

/// Pure-Dart pixel-burn redaction engine using `package:image`.
///
/// Burns solid opaque black (`#000000`) rectangles over [boxes] (expressed
/// as 0..100 percentages of image width/height) and returns re-encoded PNG
/// bytes so the underlying pixel data is permanently destroyed.
abstract final class PdfRedactionBurn {
  static Uint8List burnRedactionsOntoPng(
    Uint8List imageBytes,
    List<PdfRedactionBox> boxes,
  ) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode page image for redaction.');
    }
    if (boxes.isEmpty) {
      return Uint8List.fromList(img.encodePng(decoded));
    }

    final black = img.ColorRgba8(0, 0, 0, 255);
    for (final box in boxes) {
      final x1 = ((box.x / 100.0) * decoded.width).round().clamp(0, decoded.width - 1);
      final y1 = ((box.y / 100.0) * decoded.height).round().clamp(0, decoded.height - 1);
      final x2 = (((box.x + box.w) / 100.0) * decoded.width)
          .round()
          .clamp(x1, decoded.width - 1);
      final y2 = (((box.y + box.h) / 100.0) * decoded.height)
          .round()
          .clamp(y1, decoded.height - 1);
      img.fillRect(
        decoded,
        x1: x1,
        y1: y1,
        x2: x2,
        y2: y2,
        color: black,
      );
    }

    return Uint8List.fromList(img.encodePng(decoded));
  }
}
