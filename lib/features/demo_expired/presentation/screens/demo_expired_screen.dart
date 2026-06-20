import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/logout_helper.dart';

class DemoExpiredScreen extends StatelessWidget {
  const DemoExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo Expired'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.hourglass_disabled,
              size: 72,
            ),
            const SizedBox(height: 24),
            const Text(
              'Your MailMind demo has expired.\nPlease submit feedback.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.go('/feedback');
                },
                icon: const Icon(Icons.feedback),
                label: const Text('Submit Feedback'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await LogoutHelper.logout(context);
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
