import '../../../../network/dio_client.dart';

import '../models/chat_request.dart';
import '../models/chat_response.dart';

class ChatService {
  Future<ChatResponse> sendMessage(
    String query,
  ) async {

    final response =
        await DioClient.dio.post(
      '/api/v1/chat',

      data: ChatRequest(
        query: query,
      ).toJson(),
    );

    return ChatResponse.fromJson(
      response.data,
    );
  }
}