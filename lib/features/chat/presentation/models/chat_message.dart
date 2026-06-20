class ChatMessage {
  final String message;

  final bool isUser;

  final List<String>? memoriesUsed;

  final List<String>? emailsUsed;

  ChatMessage({
    required this.message,
    required this.isUser,
    this.memoriesUsed,
    this.emailsUsed,
  });
}