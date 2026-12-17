import '../../../../core/failures.dart';
import '../repositories/ai_key_repository.dart';

class SaveAiApiKey {
  const SaveAiApiKey(this._repository);

  final AiKeyRepository _repository;

  Future<({bool saved, Failure? failure})> call(String rawKey) async {
    final key = rawKey.trim();
    if (key.isEmpty) {
      return (
        saved: false,
        failure: const LocalFailure('API key tidak boleh kosong.'),
      );
    }
    if (key.length < 20) {
      return (
        saved: false,
        failure: const LocalFailure('API key terlihat terlalu pendek.'),
      );
    }

    await _repository.saveApiKey(key);
    return (saved: true, failure: null);
  }
}
