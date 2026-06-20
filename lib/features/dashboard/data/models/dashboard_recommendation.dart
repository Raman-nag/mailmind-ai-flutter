class DashboardRecommendation {
  final String title;
  final String description;
  final String reason;
  final String priority;

  DashboardRecommendation({
    required this.title,
    required this.description,
    required this.reason,
    required this.priority,
  });

  factory DashboardRecommendation.fromJson(
    Map<String, dynamic> json,
  ) {
    return DashboardRecommendation(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      reason: json['reason'] ?? '',
      priority: json['priority'] ?? '',
    );
  }
}
