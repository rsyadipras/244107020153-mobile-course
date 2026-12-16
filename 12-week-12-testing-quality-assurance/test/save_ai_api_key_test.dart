import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/chat/domain/repositories/ai_key_repository.dart';
import 'package:campus_notify/features/chat/domain/usecases/save_ai_api_key.dart';

class FakeAiKeyRepository implements AiKeyRepository {
  String? savedKey;
  int saveCalls = 0;

  @override
  Future<void> saveApiKey(String key) async {
    saveCalls++;
    savedKey = key;
  }

  @override
  Future<String?> readApiKey() async => savedKey;

  @override
  Future<void> clearApiKey() async => savedKey = null;
}

void main() {
  group('SaveAiApiKey', () {
    test('menerima API key yang valid (>= 20 karakter)', () async {
      final repository = FakeAiKeyRepository();
      final useCase = SaveAiApiKey(repository);

      final result = await useCase.call('AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i');

      expect(result.saved, isTrue);
      expect(result.failure, isNull);
      expect(repository.saveCalls, 1);
      expect(repository.savedKey, 'AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i');
    });

    test('menolak API key kosong', () async {
      final repository = FakeAiKeyRepository();
      final useCase = SaveAiApiKey(repository);

      final result = await useCase.call('');

      expect(result.saved, isFalse);
      expect(result.failure, isA<LocalFailure>());
      expect(result.failure!.message, contains('tidak boleh kosong'));
      expect(repository.saveCalls, 0);
    });

    test('menolak API key yang terlalu pendek (< 20 karakter)', () async {
      final repository = FakeAiKeyRepository();
      final useCase = SaveAiApiKey(repository);

      final result = await useCase.call('tooshort123');

      expect(result.saved, isFalse);
      expect(result.failure, isA<LocalFailure>());
      expect(result.failure!.message, contains('terlalu pendek'));
      expect(repository.saveCalls, 0);
    });

    test('melakukan trim pada API key sebelum validasi', () async {
      final repository = FakeAiKeyRepository();
      final useCase = SaveAiApiKey(repository);

      final result = await useCase.call(
        '  AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i  ',
      );

      expect(result.saved, isTrue);
      expect(result.failure, isNull);
      expect(repository.savedKey, 'AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i');
    });
  });
}
