import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../network/dio_client.dart';
import '../models/login_response.dart';

class AuthService {
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await DioClient.dio.post(
        '/api/v1/auth/register',
        data: {
          'full_name': name,
          'email': email,
          'password': password,
        },
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'Registration failed',
      );
    }
  }

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await DioClient.dio.post(
        '/api/v1/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('DIO ERROR: ${e.type}');
        debugPrint('DIO MESSAGE: ${e.message}');
        debugPrint('DIO RESPONSE: ${e.response?.data}');
      }

      throw Exception(
        e.response?.data['detail'] ??
            e.message ??
            'Login failed',
      );
    }
  }
}
