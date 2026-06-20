class UrgentEmailItem {
  final String subject;
  final String sender;
  final String priority;

  UrgentEmailItem({
    required this.subject,
    required this.sender,
    required this.priority,
  });

  factory UrgentEmailItem.fromJson(
    Map<String, dynamic> json,
  ) {
    return UrgentEmailItem(
      subject: json['subject'] ?? json['title'] ?? '',
      sender: json['sender'] ?? json['from'] ?? '',
      priority: json['priority'] ?? '',
    );
  }
}
