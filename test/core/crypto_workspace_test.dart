import 'dart:convert';

import 'package:fily/core/crypto/crypto_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeSha256Hex', () {
    test('known vector: "abc"', () {
      expect(
        CryptoWorkspace.computeSha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('known vector: empty input', () {
      expect(
        CryptoWorkspace.computeSha256Hex(''),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
    });

    test('byte list input equals string input', () {
      expect(
        CryptoWorkspace.computeSha256Hex([1, 2, 3]),
        CryptoWorkspace.computeSha256Hex(String.fromCharCodes([1, 2, 3])),
      );
    });
  });

  group('sanitizeJsonValue', () {
    test('drops __proto__ / constructor / prototype keys recursively', () {
      final result = CryptoWorkspace.sanitizeJsonValue({
        'a': 1,
        '__proto__': {'x': 2},
        'nested': {
          'constructor': 'boom',
          'ok': ['prototype', 3],
          'prototype': null,
        },
      })!;
      final map = result as Map<String, dynamic>;
      expect(map.keys, containsAll(['a', 'nested']));
      expect(map.containsKey('__proto__'), isFalse);
      final nested = map['nested'] as Map<String, dynamic>;
      expect(nested.keys, containsAll(['ok']));
      expect(nested.containsKey('constructor'), isFalse);
      expect(nested.containsKey('prototype'), isFalse);
      expect(nested['ok'], ['prototype', 3]);
    });

    test('returns primitives untouched', () {
      expect(CryptoWorkspace.sanitizeJsonValue(42), 42);
      expect(CryptoWorkspace.sanitizeJsonValue(null), isNull);
      expect(CryptoWorkspace.sanitizeJsonValue('s'), 's');
    });
  });

  group('encrypted workspace envelope', () {
    const passphrase = 'correct horse battery';

    Future<Map<String, dynamic>> encryptAndParse(dynamic payload) async {
      final envelope =
          await CryptoWorkspace.encryptWorkspacePayload(payload, passphrase);
      return Map<String, dynamic>.from(json.decode(envelope));
    }

    test('round-trips a nested payload', () async {
      final payload = {
        'documents': [
          {'id': 'doc-1', 'name': 'a.pdf', 'pinned': true},
          {'id': 'doc-2', 'name': 'b.xlsx', 'pinned': false},
        ],
        'user': {
          'name': 'Alexander Wright',
          'isGuest': true,
        },
        'count': 2,
      };
      final envelope = await CryptoWorkspace.encryptWorkspacePayload(
        payload,
        passphrase,
      );
      final decoded =
          await CryptoWorkspace.decryptWorkspacePayload<Map<String, dynamic>>(
        envelope,
        passphrase,
      );
      expect(decoded, payload);
    });

    test('envelope shape matches web EncryptedWorkspaceEnvelope', () async {
      final env = await encryptAndParse({'x': 1});
      expect(env['format'], 'fily-encrypted-v1');
      expect(env['cipher'], 'AES-256-GCM');
      expect(env['kdf'], 'PBKDF2-SHA256');
      expect(env['iterations'], 210000);
      expect(base64Decode(env['salt']! as String).length, 16);
      expect(base64Decode(env['iv']! as String).length, 12);
      // WebCrypto layout: cipherText || 16-byte tag.
      expect(base64Decode(env['ciphertext']! as String).length, greaterThan(16));
      expect(env['createdAt'], isA<String>());
      // 2-space pretty print, as JSON.stringify(obj, null, 2).
      final raw =
          await CryptoWorkspace.encryptWorkspacePayload({'x': 1}, passphrase);
      expect(raw.contains('\n  "format"'), isTrue);
    });

    test('drops pollution keys from the decrypted payload', () async {
      final payload = <String, dynamic>{
        'a': 1,
        '__proto__': 'injected',
        'constructor': 'boom',
      };
      final envelope = await CryptoWorkspace.encryptWorkspacePayload(
        payload,
        passphrase,
      );
      final decoded = await CryptoWorkspace
          .decryptWorkspacePayload<Map<String, dynamic>>(envelope, passphrase);
      expect(decoded, {'a': 1});
    });

    test('wrong passphrase throws FilyCryptoException', () async {
      final envelope =
          await CryptoWorkspace.encryptWorkspacePayload({'x': 1}, passphrase);
      await expectLater(
        CryptoWorkspace.decryptWorkspacePayload<dynamic>(
          envelope,
          'wrong passphrase here',
        ),
        throwsA(isA<FilyCryptoException>().having(
          (e) => e.message,
          'message',
          'Invalid passphrase or corrupted data.',
        )),
      );
    });

    test('short passphrase rejected on encrypt', () async {
      await expectLater(
        CryptoWorkspace.encryptWorkspacePayload({'x': 1}, 'short'),
        throwsA(isA<FilyCryptoException>().having(
          (e) => e.message,
          'message',
          'Passphrase must be at least 6 characters.',
        )),
      );
    });

    test('non-JSON input rejected', () async {
      await expectLater(
        CryptoWorkspace.decryptWorkspacePayload<dynamic>('not json at all', passphrase),
        throwsA(isA<FilyCryptoException>().having(
          (e) => e.message,
          'message',
          'Not a valid encrypted Fily workspace file.',
        )),
      );
    });

    test('wrong format rejected', () async {
      final env = await encryptAndParse({'x': 1});
      env['format'] = 'fily-encrypted-v2';
      await expectLater(
        CryptoWorkspace.decryptWorkspacePayload<dynamic>(
          json.encode(env),
          passphrase,
        ),
        throwsA(isA<FilyCryptoException>()),
      );
    });

    test('corrupted tag rejected', () async {
      final env = await encryptAndParse({'x': 1});
      final cipher = base64Decode(env['ciphertext']! as String);
      cipher[cipher.length - 1] ^= 0xFF; // flip a tag bit
      env['ciphertext'] = base64.encode(cipher);
      await expectLater(
        CryptoWorkspace.decryptWorkspacePayload<dynamic>(
          json.encode(env),
          passphrase,
        ),
        throwsA(isA<FilyCryptoException>().having(
          (e) => e.message,
          'message',
          'Invalid passphrase or corrupted data.',
        )),
      );
    });
  });
}
