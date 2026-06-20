import 'dashboard_action_item.dart';
import 'dashboard_recommendation.dart';
import 'urgent_email_item.dart';

class DashboardHomeData {
  final List<DashboardActionItem> todayTasks;
  final List<DashboardActionItem> upcomingDeadlines;
  final List<UrgentEmailItem> urgentEmails;
  final List<DashboardRecommendation> recommendations;
  final String recommendationAnswer;

  DashboardHomeData({
    required this.todayTasks,
    required this.upcomingDeadlines,
    required this.urgentEmails,
    required this.recommendations,
    required this.recommendationAnswer,
  });
}
