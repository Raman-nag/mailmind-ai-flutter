import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../core/token_storage.dart';
import '../../../../network/api_constants.dart';

import '../models/email_model.dart';

class EmailService {
  Future<List<EmailModel>> getEmails() async {
    final token = await TokenStorage.getToken();

    final url = '${ApiConstants.baseUrl}/api/v1/emails';

    if (kDebugMode) {
      debugPrint('EMAIL SERVICE: fetching inbox');
      debugPrint('EMAIL URL: $url');
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (kDebugMode) {
      debugPrint('EMAIL RESPONSE STATUS: ${response.statusCode}');
    }

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      if (kDebugMode) {
        debugPrint('EMAIL COUNT RECEIVED: ${data.length}');
      }

      return data
          .map(
            (email) => EmailModel.fromJson(email),
          )
          .toList();
    }

    throw Exception(
      'Failed to load emails. Status Code: ${response.statusCode}',
    );
  }
}
