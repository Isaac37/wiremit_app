import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Storage keys, in one place so they never collide.
abstract final class Keys {
  static const theme = 'theme';
  static const balanceHidden = 'balance_hidden';
  static const identity = 'identity';
  static const inWallet = 'in_wallet';
  static const fileKey = 'file_key';
}

/// Key-value store backed by the phone's secure keystore.
class Store {
  Store([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);
}
