import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/security/secure_storage.dart';
import '../../domain/repositories/ai_key_repository.dart';

class SecureAiKeyRepository implements AiKeyRepository {
  SecureAiKeyRepository({FlutterSecureStorage? storage})
    : _storage = storage ?? createSecureStorage();

  final FlutterSecureStorage _storage;
  static const _apiKeyKey = 'ai_api_key';

  @override
  Future<String?> readApiKey() => _storage.read(key: _apiKeyKey);

  @override
  Future<void> saveApiKey(String key) =>
      _storage.write(key: _apiKeyKey, value: key);

  @override
  Future<void> clearApiKey() => _storage.delete(key: _apiKeyKey);
}
