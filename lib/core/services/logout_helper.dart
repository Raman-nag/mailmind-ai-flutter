import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../token_storage.dart';
import 'auth_storage_service.dart';

class LogoutHelper {
  static Future<void> logout(BuildContext context) async {
    await TokenStorage.clearToken();
    await AuthStorageService().deleteToken();
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();

    if (context.mounted) {
      context.go('/login');
    }
  }
}
