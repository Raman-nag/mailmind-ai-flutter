class EmailModel {
  final String id;
  final String sender;
  final String subject;
  final String body;
  final String summary;
  final String priority;
  final String category;
  final String? deadline;
  final String receivedAt;

  EmailModel({
    required this.id,
    required this.sender,
    required this.subject,
    required this.body,
    required this.summary,
    required this.priority,
    required this.category,
    required this.deadline,
    required this.receivedAt,
  });

  factory EmailModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return EmailModel(
      id: json["id"] ?? "",
      sender: json["sender"] ?? "",
      subject: json["subject"] ?? "",
      body: json["body"] ?? "",
      summary: json["summary"] ?? "",
      priority: json["priority"] ?? "",
      category: json["category"] ?? "",
      deadline: json["deadline"],
      receivedAt: json["received_at"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "sender": sender,
      "subject": subject,
      "body": body,
      "summary": summary,
      "priority": priority,
      "category": category,
      "deadline": deadline,
      "received_at": receivedAt,
    };
  }
}