import 'package:fily/core/security/redaction_presets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RedactionPresets', () {
    test('exposes the 5 web presets with verbatim ids/labels/descriptions', () {
      expect(RedactionPresets.all, hasLength(5));
      expect(
        RedactionPresets.all
            .map((p) => '${p.id}|${p.label}|${p.description}')
            .toList(),
        [
          'emails|Emails|Email addresses',
          'phones|Phones|Phone numbers',
          'cards|Card #|16-digit payment card numbers',
          'ibans|IBAN|International bank account numbers',
          'ids|National ID|Tax / National ID numbers (XXX-XX-XXXX)',
        ],
      );
    });

    test('byId falls back to emails for unknown ids', () {
      expect(RedactionPresets.byId('cards'), same(RedactionPresets.cards));
      expect(RedactionPresets.byId('nope'), same(RedactionPresets.emails));
    });

    test('emails matches and redacts', () {
      const email = 'Contact alex.wright+cc@example.co for details';
      final redacted = RedactionPresets.emails.applyTo(email);
      expect(redacted, 'Contact •••• for details');
      expect(RedactionPresets.emails.applyTo('no address here'),
          'no address here');
    });

    test('phones matches a US number with extensions', () {
      final text = 'Call +1 415-555-2671 ext. 12 now.';
      final redacted = RedactionPresets.phones.applyTo(text);
      expect(RedactionPresets.phones.regex.hasMatch(text), isTrue);
      expect(redacted, isNot(text));
    });

    test('cards matches 16-digit numbers (with and without separators)', () {
      expect(RedactionPresets.cards.regex.hasMatch('4242424242424242'), isTrue);
      expect(RedactionPresets.cards.regex.hasMatch('4242 4242 4242 4242'), isTrue);
      expect(RedactionPresets.cards.regex.hasMatch('4242-4242-4242-4242'),
          isTrue);
      // 15 digits must not match.
      expect(RedactionPresets.cards.regex.hasMatch('424242424242424'), isFalse);
    });

    test('ibans matches SWIFT-style account numbers', () {
      expect(RedactionPresets.ibans.regex.hasMatch('DE89370400440532013000'),
          isTrue);
      expect(RedactionPresets.ibans.regex.hasMatch('DE8937'), isFalse);
    });

    test('ids matches XXX-XX-XXXX national ids', () {
      expect(RedactionPresets.ids.applyTo('ID 123-45-6789 ok'),
          'ID •••• ok');
      expect(RedactionPresets.ids.regex.hasMatch('1234-56-789'), isFalse);
    });

    test('applyTo supports a custom replacement', () {
      expect(
        RedactionPresets.ids.applyTo('ID 123-45-6789', '***'),
        'ID ***',
      );
    });
  });
}
