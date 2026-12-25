import 'dart:typed_data';

import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/pdf/pdf_redaction_burn.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('PdfRedactionBurn burns target box black and preserves outside pixels',
      () {
    final canvas = img.Image(width: 100, height: 100);
    img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));
    final inputBytes = Uint8List.fromList(img.encodePng(canvas));

    final outputBytes = PdfRedactionBurn.burnRedactionsOntoPng(
      inputBytes,
      const [
        PdfRedactionBox(id: 'r1', x: 20, y: 20, w: 30, h: 30),
      ],
    );
    final decoded = img.decodePng(outputBytes)!;
    final inside = decoded.getPixel(35, 35);
    final outside = decoded.getPixel(5, 5);

    expect(inside.r, 0);
    expect(inside.g, 0);
    expect(inside.b, 0);
    expect(outside.r, 255);
    expect(outside.g, 255);
    expect(outside.b, 255);
  });
}
