class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
    this.isFallback = false,
  });

  const ChatMessage.user(this.text) : isUser = true, isFallback = false;

  const ChatMessage.assistant(this.text, {this.isFallback = false})
    : isUser = false;

  final String text;
  final bool isUser;
  final bool isFallback;
}
