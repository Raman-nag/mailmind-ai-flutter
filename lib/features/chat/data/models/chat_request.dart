class ChatRequest {
  final String query;

  ChatRequest({
    required this.query,
  });

  Map<String, dynamic> toJson() {
    return {
      'query': query,
    };
  }
}