import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:crypto/crypto.dart' as sha;

/// Pure-Dart port of `Fily-web/src/utils/cryptoWorkspace.ts`.
///
/// Compatibility contract (kept byte-compatible with the web app so a file
/// exported in Fily-web can be imported here and vice versa):
///  - KDF: PBKDF2-SHA256, **210 000 iterations**, 256-bit AES key
///  - Cipher: AES-256-GCM with 16-byte salt, 12-byte IV
///  - WebCrypto's `encrypt()` output is `cipherText || tag(16)`; the
///    `cryptography` package keeps the tag separate in `SecretBox.mac`, so
///    the envelope's `ciphertext` field stores `cipherText + mac` — the
///    exact byte layout WebCrypto produces.
///  - Envelope: `fily-encrypted-v1` JSON, keys in web order, 2-space indent.
abstract final class CryptoWorkspace {
  static const String formatV1 = 'fily-encrypted-v1';
  static const int pbkdf2Iterations = 210000;
  static const int saltLength = 16;
  static const int ivLength = 12;
  static const int macLength = 16;
  static const int minPassphraseLength = 6;

  // --- SHA-256 -------------------------------------------------------------

  /// Hex SHA-256 of a String (UTF-8) or byte list. Web `computeSha256Hex`.
  static String computeSha256Hex(Object input) {
    final bytes = switch (input) {
      String s => utf8.encode(s),
      Uint8List u => u,
      List<int> l => Uint8List.fromList(l),
      _ => throw ArgumentError.value(
          input,
          'input',
          'Expected String or byte list',
        ),
    };
    return sha.sha256.convert(bytes).toString();
  }

  // --- JSON pollution guard ---------------------------------------------------

  /// Drops `__proto__` / `constructor` / `prototype` keys recursively.
  /// Web `sanitizeJsonValue`.
  static Object? sanitizeJsonValue(Object? value) {
    if (value is Map) {
      final safe = <String, Object?>{};
      value.forEach((k, v) {
        final key = k.toString();
        if (key == '__proto__' || key == 'constructor' || key == 'prototype') {
          return;
        }
        safe[key] = sanitizeJsonValue(v);
      });
      return safe;
    }
    if (value is List) {
      return value.map(sanitizeJsonValue).toList();
    }
    return value;
  }

  // --- AES-256-GCM workspace envelope -------------------------------------

  /// Encrypts `payload` (JSON-serializable) with `passphrase` and returns
  /// the pretty-printed `fily-encrypted-v1` envelope, matching the web
  /// `encryptWorkspacePayload` byte-for-byte (modulo salt/IV/createdAt).
  static Future<String> encryptWorkspacePayload(
    dynamic payload,
    String passphrase, {
    SecureRandom? random,
  }) async {
    if (passphrase.trim().length < minPassphraseLength) {
      throw const FilyCryptoException(
        'Passphrase must be at least 6 characters.',
      );
    }
    final rng = random ?? SecureRandom.defaultRandom;
    final salt = _randomBytes(rng, saltLength);
    final iv = _randomBytes(rng, ivLength);

    final key = await _deriveWorkspaceKey(passphrase, salt);
    final plaintext = utf8.encode(json.encode(payload));
    final aes = AesGcm.with256bits();
    try {
      final box = await aes.encrypt(
        plaintext,
        secretKey: key,
        nonce: iv,
      );

      // WebCrypto layout: ciphertext bytes = cipherText || tag(16).
      final tag = box.mac.bytes;
      if (tag.length != macLength) {
        throw FilyCryptoException('Unexpected GCM tag length: ${tag.length}');
      }
      final combined = <int>[...box.cipherText, ...tag];

      // Key order mirrors the web `EncryptedWorkspaceEnvelope` interface.
      final envelope = <String, dynamic>{
        'format': formatV1,
        'cipher': 'AES-256-GCM',
        'kdf': 'PBKDF2-SHA256',
        'iterations': pbkdf2Iterations,
        'salt': base64.encode(salt),
        'iv': base64.encode(iv),
        'ciphertext': base64.encode(combined),
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      };
      return const JsonEncoder.withIndent('  ').convert(envelope);
    } finally {
      key.destroy();
    }
  }

  /// Decrypts a `fily-encrypted-v1` envelope and returns the sanitized,
  /// parsed payload. Throws [FilyCryptoException] on format errors or a
  /// wrong passphrase.
  static Future<T> decryptWorkspacePayload<T>(
    String rawText,
    String passphrase,
  ) async {
    final dynamic parsed;
    try {
      parsed = json.decode(rawText);
    } on FormatException {
      throw const FilyCryptoException(
        'Not a valid encrypted Fily workspace file.',
      );
    }
    if (parsed is! Map) {
      throw const FilyCryptoException(
        'Not a valid encrypted Fily workspace file.',
      );
    }
    final env = Map<String, dynamic>.from(parsed);
    final format = env['format'];
    final saltB64 = env['salt'];
    final ivB64 = env['iv'];
    final cipherB64 = env['ciphertext'];
    if (format != formatV1 ||
        saltB64 is! String ||
        ivB64 is! String ||
        cipherB64 is! String) {
      throw const FilyCryptoException(
        'Not a valid encrypted Fily workspace file.',
      );
    }

    final Uint8List salt;
    final Uint8List iv;
    final Uint8List combined;
    try {
      salt = base64Decode(saltB64);
      iv = base64Decode(ivB64);
      combined = base64Decode(cipherB64);
    } on FormatException {
      throw const FilyCryptoException(
        'Not a valid encrypted Fily workspace file.',
      );
    }
    if (combined.length < macLength + 1) {
      throw const FilyCryptoException(
        'Not a valid encrypted Fily workspace file.',
      );
    }

    final key = await _deriveWorkspaceKey(passphrase, salt);
    try {
      final aes = AesGcm.with256bits();
      // The web envelope carries `iv` separately from `ciphertext`
      // (cipherText || mac), so rebuild the box as nonce || (cipherText
      // || mac) before decryption.
      final full = <int>[...iv, ...combined];
      final boxed = SecretBox.fromConcatenation(full,
          nonceLength: iv.length, macLength: macLength);
      final List<int> cleartext;
      try {
        cleartext = await aes.decrypt(boxed, secretKey: key);
      } on SecretBoxAuthenticationError {
        throw const FilyCryptoException(
          'Invalid passphrase or corrupted data.',
        );
      }
      final text = utf8.decode(cleartext);
      final dynamic decoded;
      try {
        decoded = json.decode(text);
      } on FormatException {
        throw const FilyCryptoException('Corrupted workspace payload.');
      }
      return sanitizeJsonValue(decoded) as T;
    } finally {
      key.destroy();
    }
  }

  static Future<SecretKey> _deriveWorkspaceKey(
    String passphrase,
    List<int> salt,
  ) async {
    final kdf = Pbkdf2.hmacSha256(
      iterations: pbkdf2Iterations,
      bits: 256,
    );
    final passphraseKey = SecretKey(utf8.encode(passphrase));
    try {
      return await kdf.deriveKey(
        secretKey: passphraseKey,
        nonce: salt,
      );
    } finally {
      passphraseKey.destroy();
    }
  }

  static Uint8List _randomBytes(math.Random random, int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }
}

/// Thrown for every cryptoWorkspace failure (passphrase, format, auth).
final class FilyCryptoException implements Exception {
  const FilyCryptoException(this.message);

  final String message;

  @override
  String toString() => 'FilyCryptoException: $message';
}
