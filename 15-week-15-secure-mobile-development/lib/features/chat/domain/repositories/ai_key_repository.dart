abstract class AiKeyRepository {
  Future<String?> readApiKey();
  Future<void> saveApiKey(String key);
  Future<void> clearApiKey();
}
