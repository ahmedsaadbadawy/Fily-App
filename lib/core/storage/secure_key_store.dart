import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Vault passphrase-at-rest (plan §1.1: "passphrase-at-rest (Keychain/Keystore)").
///
/// The passphrase is the only secret at rest: the `.fily` vault file is
/// itself the ciphertext, and settings (theme/lang/mode) are never stored
/// through this class. An interface keeps [OfflineVaultService] testable
/// without platform plugins.
abstract interface class VaultKeyStore {
  Future<String?> readPassphrase();

  Future<void> writePassphrase(String passphrase);

  Future<bool> hasPassphrase();

  Future<void> clearPassphrase();
}

/// Platform-backed implementation on top of `flutter_secure_storage`
/// (Keychain on Apple, Keystore on Android/Windows, libsecret on Linux).
final class SecureKeyStore implements VaultKeyStore {
  SecureKeyStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _passphraseKey = 'fily_vault_passphrase';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readPassphrase() => _storage.read(key: _passphraseKey);

  @override
  Future<void> writePassphrase(String passphrase) =>
      _storage.write(key: _passphraseKey, value: passphrase);

  @override
  Future<bool> hasPassphrase() => _storage.containsKey(key: _passphraseKey);

  @override
  Future<void> clearPassphrase() => _storage.delete(key: _passphraseKey);
}
