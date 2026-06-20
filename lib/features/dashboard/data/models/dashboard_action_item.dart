class DashboardActionItem {
  final String title;
  final String priority;
  final String status;
  final String? dueDate;

  DashboardActionItem({
    required this.title,
    required this.priority,
    required this.status,
    required this.dueDate,
  });

  factory DashboardActionItem.fromJson(
    Map<String, dynamic> json,
  ) {
    return DashboardActionItem(
      title: json['title'] ?? '',
      priority: json['priority'] ?? '',
      status: json['status'] ?? '',
      dueDate: json['due_date'] ?? json['deadline'],
    );
  }
}
