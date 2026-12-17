import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/features/auth/data/sources/token_store.dart';
import 'package:campus_notify/features/chat/data/sources/secure_ai_key_repository.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  test('menyimpan dan membaca token sesi', () async {
    final store = SecureTokenStore();

    await store.save(access: 'access-123', refresh: 'refresh-456');

    expect(await store.readAccess(), 'access-123');
    expect(await store.readRefresh(), 'refresh-456');
  });

  test('logout hanya menghapus token sesi, bukan data aman lain', () async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'ai_api_key': 'AIza-dummy-test-key-1234567890',
    });
    final store = SecureTokenStore();
    final aiKeys = SecureAiKeyRepository();
    await store.save(access: 'access-123', refresh: 'refresh-456');

    await store.clear();

    expect(await store.readAccess(), isNull);
    expect(await store.readRefresh(), isNull);
    // API key Gemini tidak boleh ikut terhapus oleh logout.
    expect(await aiKeys.readApiKey(), 'AIza-dummy-test-key-1234567890');
  });

  test('clear bersifat idempoten saat token belum pernah disimpan', () async {
    final store = SecureTokenStore();

    await store.clear();

    expect(await store.readAccess(), isNull);
    expect(await store.readRefresh(), isNull);
  });
}
