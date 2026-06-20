import 'package:dio/dio.dart';
import '../../../../network/dio_client.dart';

class FeedbackService {
  Future<void> submitFeedback({
    required String message,
    required int rating,
  }) async {
    try {
      await DioClient.dio.post(
        '/api/v1/feedback',
        data: {
          'feedback_text': message,
          'rating': rating,
        },
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final detail = data is Map<String, dynamic>
          ? data['detail']
          : data;

      throw Exception(
        detail?.toString() ?? 'Failed to submit feedback',
      );
    }
  }
}