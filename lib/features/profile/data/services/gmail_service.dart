import 'package:dio/dio.dart';

import '../../../../network/dio_client.dart';

class GmailService {
  Future<String> connectGmail() async {
    final response =
        await DioClient.dio.get(
      '/api/v1/gmail/connect',
    );

    return response
        .data['authorization_url'];
  }

  Future<Map<String, dynamic>>
      syncGmail() async {
    final response =
        await DioClient.dio.get(
      '/api/v1/gmail/sync',
    );

    return Map<String, dynamic>.from(
      response.data,
    );
  }
}