import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  final pages = const [
    _OnboardingPageData(
      icon: Icons.smart_toy_rounded,
      title: 'Welcome to MailMind AI',
      body:
          'Your AI-powered email assistant. Summarize emails, manage tasks, track deadlines, and chat with your inbox.',
    ),
    _OnboardingPageData(
      icon: Icons.auto_awesome_rounded,
      title: 'What MailMind Can Do',
      body:
          'Summarize emails, extract tasks, detect deadlines, prioritize urgent emails, generate recommendations, and chat with your inbox.',
    ),
    _OnboardingPageData(
      icon: Icons.verified_user_rounded,
      title: 'Privacy & Security',
      body:
          'Your Gmail data remains yours. OAuth is secured and MailMind does not store your Gmail password.',
    ),
    _OnboardingPageData(
      icon: Icons.rocket_launch_rounded,
      title: 'Get Started',
      body: 'Let MailMind organize the noise so you can focus on what matters.',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('mailmind_onboarding_completed', true);

    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final isLast = page == pages.length - 1;

    return Scaffold(
      body: MailMindBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: finish,
                    child: const Text('Skip'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: controller,
                    itemCount: pages.length,
                    onPageChanged: (value) => setState(() => page = value),
                    itemBuilder: (context, index) {
                      final item = pages[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          MailMindCard(
                            padding: const EdgeInsets.all(34),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFEDE9FE), Color(0xFFFFFFFF)],
                            ),
                            child: Icon(
                              item.icon,
                              size: 92,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 34),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item.body,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                  color: AppTheme.textSecondary,
                                  height: 1.55,
                                ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: index == page ? 22 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == page
                            ? AppTheme.primary
                            : AppTheme.primaryLight.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                GradientButton(
                  onPressed: isLast
                      ? finish
                      : () => controller.nextPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOut,
                          ),
                  child: Text(isLast ? 'Start Using MailMind' : 'Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final IconData icon;
  final String title;
  final String body;

  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.body,
  });
}
