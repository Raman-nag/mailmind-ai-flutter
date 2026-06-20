class DashboardStats {
  final int totalEmails;
  final int summarizedEmails;
  final int pendingSummaries;

  DashboardStats({
    required this.totalEmails,
    required this.summarizedEmails,
    required this.pendingSummaries,
  });

  factory DashboardStats.fromJson(
    Map<String, dynamic> json,
  ) {
    return DashboardStats(
      totalEmails: json['total_emails'],
      summarizedEmails: json['summarized_emails'],
      pendingSummaries: json['pending_summaries'],
    );
  }
}