import 'package:fily/core/security/url_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sanitizeFilename', () {
    test('strips control characters', () {
      expect(UrlSanitizer.sanitizeFilename('a\u0007b.pdf'), 'ab.pdf');
    });

    test('neutralizes path separators and wildcard chars', () {
      expect(UrlSanitizer.sanitizeFilename('a/b\\c?.pdf'), 'a_b_c_.pdf');
      expect(UrlSanitizer.sanitizeFilename('a<b>c|d*e.pdf'), 'a_b_c_d_e.pdf');
    });

    test('collapses dot runs and leading dots', () {
      expect(UrlSanitizer.sanitizeFilename('a...b.pdf'), 'a.b.pdf');
      expect(UrlSanitizer.sanitizeFilename('..hidden.pdf'), 'hidden.pdf');
    });

    test('falls back to fily_document when stripped input collapses', () {
      expect(UrlSanitizer.sanitizeFilename(''), 'fily_document');
      // '..' -> '.' (dot-run collapse) -> '' (leading-dot strip) -> fallback.
      expect(UrlSanitizer.sanitizeFilename('..'), 'fily_document');
    });

    test('caps length at 120', () {
      final long = 'a' * 150;
      expect(UrlSanitizer.sanitizeFilename(long).length, 120);
    });

    test('appends fallback extension only when missing', () {
      expect(UrlSanitizer.sanitizeFilename('report', '.pdf'), 'report.pdf');
      expect(UrlSanitizer.sanitizeFilename('report.PDF', '.pdf'), 'report.PDF');
    });
  });

  group('isSafeExternalUrl', () {
    test('accepts only http/https', () {
      expect(UrlSanitizer.isSafeExternalUrl('https://example.com'), isTrue);
      expect(UrlSanitizer.isSafeExternalUrl('http://example.com'), isTrue);
      expect(
          UrlSanitizer.isSafeExternalUrl('ftp://example.com'), isFalse);
      expect(
          UrlSanitizer.isSafeExternalUrl('file:///C:/x'), isFalse);
      expect(
          UrlSanitizer.isSafeExternalUrl('javascript:alert(1)'), isFalse);
      expect(UrlSanitizer.isSafeExternalUrl('data:text/html,hi'), isFalse);
      expect(UrlSanitizer.isSafeExternalUrl('mailto:x@y.z'), isFalse);
      expect(UrlSanitizer.isSafeExternalUrl('not a url'), isFalse);
    });
  });

  group('isShareableUrl', () {
    test('adds mailto: on top of the http(s) rule', () {
      expect(UrlSanitizer.isShareableUrl('mailto:x@y.z'), isTrue);
      expect(UrlSanitizer.isShareableUrl('https://example.com'), isTrue);
      expect(UrlSanitizer.isShareableUrl('ftp://example.com'), isFalse);
    });
  });
}
