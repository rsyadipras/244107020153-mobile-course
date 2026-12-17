import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/security/secure_storage.dart';
import '../../domain/repositories/token_store.dart';

/// Implementasi [TokenStore] di atas secure storage OS (Keystore/Keychain).
class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? createSecureStorage();

  final FlutterSecureStorage _storage;
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  @override
  Future<void> save({required String access, required String refresh}) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  @override
  Future<String?> readAccess() => _storage.read(key: _accessKey);

  @override
  Future<String?> readRefresh() => _storage.read(key: _refreshKey);

  /// Hanya menghapus dua key milik sesi.
  ///
  /// Sebelumnya method ini memakai `deleteAll()` sehingga logout ikut
  /// menghapus data aman lain (mis. `ai_api_key`) dan menyulitkan audit
  /// cakupan data yang dihapus.
  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
