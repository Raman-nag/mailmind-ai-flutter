import '../../../../network/dio_client.dart';
import '../models/dashboard_action_item.dart';
import '../models/dashboard_home_data.dart';
import '../models/dashboard_recommendation.dart';
import '../models/dashboard_stats.dart';
import '../models/urgent_email_item.dart';

class DashboardService {
  Future<DashboardStats> getStats() async {
    final response = await DioClient.dio.get(
      '/api/v1/dashboard/stats',
    );

    return DashboardStats.fromJson(response.data);
  }

  Future<DashboardHomeData> getDashboardHomeData() async {
    final responses = await Future.wait([
      DioClient.dio.get('/api/v1/dashboard/today-tasks'),
      DioClient.dio.get('/api/v1/dashboard/upcoming-deadlines'),
      DioClient.dio.get('/api/v1/dashboard/urgent-emails'),
      DioClient.dio.get('/api/v1/dashboard/recommended-actions'),
    ]);

    final todayTasksData =
        responses[0].data as Map<String, dynamic>;
    final upcomingDeadlinesData =
        responses[1].data as Map<String, dynamic>;
    final urgentEmailsData =
        responses[2].data as Map<String, dynamic>;
    final recommendationsData =
        responses[3].data as Map<String, dynamic>;

    return DashboardHomeData(
      todayTasks: _mapActions(
        todayTasksData['actions'],
      ),
      upcomingDeadlines: _mapActions(
        upcomingDeadlinesData['actions'] ??
            upcomingDeadlinesData['deadlines'],
      ),
      urgentEmails: _mapUrgentEmails(
        urgentEmailsData['emails'] ??
            urgentEmailsData['urgent_emails'],
      ),
      recommendations: _mapRecommendations(
        recommendationsData['recommendations'],
      ),
      recommendationAnswer:
          recommendationsData['answer'] ?? '',
    );
  }

  List<DashboardActionItem> _mapActions(
    dynamic data,
  ) {
    return (data as List? ?? [])
        .map(
          (item) => DashboardActionItem.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  List<UrgentEmailItem> _mapUrgentEmails(
    dynamic data,
  ) {
    return (data as List? ?? [])
        .map(
          (item) => UrgentEmailItem.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  List<DashboardRecommendation> _mapRecommendations(
    dynamic data,
  ) {
    return (data as List? ?? [])
        .map(
          (item) => DashboardRecommendation.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}
