import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_navigation.dart';
import '../core/token_storage.dart';

class AuthInterceptor extends Interceptor {
  static const _demoExpiredMessage = 'Demo access has expired.';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await TokenStorage.getToken();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    if (_isDemoExpiredResponse(err)) {
      Future.microtask(() {
        final context = rootNavigatorKey.currentContext;

        if (context != null && context.mounted) {
          context.go('/demo-expired');
        }
      });
    }

    handler.next(err);
  }

  bool _isDemoExpiredResponse(DioException err) {
    if (err.response?.statusCode != 403) {
      return false;
    }

    final data = err.response?.data;
    final detail = data is Map<String, dynamic>
        ? data['detail']
        : data;

    return detail == _demoExpiredMessage;
  }
}
