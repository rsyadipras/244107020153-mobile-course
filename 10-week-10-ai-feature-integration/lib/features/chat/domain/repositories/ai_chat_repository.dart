import '../../../../core/failures.dart';
import '../entities/chat_message.dart';

abstract class AiChatRepository {
  Future<({String? reply, Failure? failure})> ask({
    required String systemPrompt,
    required List<ChatMessage> history,
    required String question,
  });
}
