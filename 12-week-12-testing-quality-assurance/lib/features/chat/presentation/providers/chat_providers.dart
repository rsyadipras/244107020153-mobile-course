import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../announcements/presentation/providers/announcement_providers.dart';
import '../../data/repositories/gemini_chat_repository_impl.dart';
import '../../data/sources/secure_ai_key_repository.dart';
import '../../domain/api_key_mask.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/repositories/ai_key_repository.dart';
import '../../domain/usecases/ask_campus_assistant.dart';
import '../../domain/usecases/save_ai_api_key.dart';

final aiKeyRepositoryProvider = Provider<AiKeyRepository>((ref) {
  return SecureAiKeyRepository();
});

final saveAiApiKeyProvider = Provider<SaveAiApiKey>((ref) {
  return SaveAiApiKey(ref.watch(aiKeyRepositoryProvider));
});

final aiChatRepositoryProvider = Provider<AiChatRepository>((ref) {
  return GeminiChatRepositoryImpl(
    keyRepository: ref.watch(aiKeyRepositoryProvider),
  );
});

final askCampusAssistantProvider = Provider<AskCampusAssistant>((ref) {
  return AskCampusAssistant(
    ref.watch(aiChatRepositoryProvider),
    ref.watch(announcementRepositoryProvider),
  );
});

final aiApiKeyStatusProvider = FutureProvider<String>((ref) async {
  return maskApiKey(await ref.watch(aiKeyRepositoryProvider).readApiKey());
});

class ChatState {
  const ChatState({this.messages = const [], this.isLoading = false});

  final List<ChatMessage> messages;
  final bool isLoading;

  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading}) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);

class ChatNotifier extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

  Future<void> send(String text) async {
    final question = text.trim();
    if (question.isEmpty || state.isLoading) return;

    final history = List<ChatMessage>.unmodifiable(state.messages);
    state = state.copyWith(
      messages: [...state.messages, ChatMessage.user(question)],
      isLoading: true,
    );

    final result = await ref
        .read(askCampusAssistantProvider)
        .call(question: question, history: history);

    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage.assistant(result.reply, isFallback: result.usedFallback),
      ],
      isLoading: false,
    );
  }

  void clear() => state = const ChatState();
}
