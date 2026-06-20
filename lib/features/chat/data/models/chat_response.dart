class ChatResponse {
  final String answer;

  final List<String> memoriesUsed;

  final List<String> emailsUsed;

  ChatResponse({
    required this.answer,
    required this.memoriesUsed,
    required this.emailsUsed,
  });

  factory ChatResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return ChatResponse(
      answer: json['answer'],

      memoriesUsed:
          List<String>.from(
        json['memories_used'],
      ),

      emailsUsed:
          List<String>.from(
        json['emails_used'],
      ),
    );
  }
}