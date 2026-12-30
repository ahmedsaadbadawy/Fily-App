import 'dart:convert';
import 'dart:typed_data';

/// Removes the two non-deterministic values the `pdf` package embeds in every
/// document (`/CreationDate` = now and `/ID` = secure random) while preserving
/// byte offsets of the cross-reference table. Same-length substitutions keep
/// canonicalized PDFs hash-stable for fixed input.
abstract final class PdfCanonical {
  static const String _fixedDate = 'D:20260101000000Z';

  static Uint8List canonicalize(Uint8List bytes) {
    // latin1 is a lossless 1:1 byte <-> code unit mapping for PDF bytes.
    var text = latin1.decode(bytes);

    text = text.replaceAllMapped(
      RegExp(r'(/CreationDate\s*\()([^)]*)(\))'),
      (m) {
        final inner = m.group(2) ?? '';
        final replacement = _sameLength(_fixedDate, inner.length);
        return '${m.group(1)}$replacement${m.group(3)}';
      },
    );

    // Literal/hex trailer ID array: /ID [<hex...><hex...>]
    text = text.replaceAllMapped(
      RegExp(
        r'(/ID\s*\[\s*)(<[0-9A-Fa-f\s]*>)(\s*)(<[0-9A-Fa-f\s]*>)(\s*\])',
      ),
      (m) {
        final first = _zeroHex(m.group(2)!);
        final second = _zeroHex(m.group(4)!);
        return '${m.group(1)}$first${m.group(3)}$second${m.group(5)}';
      },
    );

    // Fallback for literal ID strings: /ID [(...)(...)]
    text = text.replaceAllMapped(
      RegExp(r'(/ID\s*\[\s*\()([^)]*)(\)\s*\()([^)]*)(\)\s*\])'),
      (m) {
        final first = '0' * (m.group(2) ?? '').length;
        final second = '0' * (m.group(4) ?? '').length;
        return '${m.group(1)}$first${m.group(3)}$second${m.group(5)}';
      },
    );

    return Uint8List.fromList(latin1.encode(text));
  }

  static String _sameLength(String value, int length) {
    if (length <= 0) return '';
    if (value.length == length) return value;
    if (value.length > length) return value.substring(0, length);
    return value.padRight(length, '0');
  }

  static String _zeroHex(String match) {
    final buffer = StringBuffer();
    for (final code in match.codeUnits) {
      if (code == 0x30) {
        buffer.write('0');
      } else if ((code >= 0x30 && code <= 0x39) ||
          (code >= 0x41 && code <= 0x46) ||
          (code >= 0x61 && code <= 0x66)) {
        buffer.write('0');
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }
}
