import 'package:go_router/go_router.dart';

import 'core/navigation/app_navigation.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/onboarding_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/chat/presentation/screens/chat_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/demo_expired/presentation/screens/demo_expired_screen.dart';
import 'features/feedback/presentation/screens/feedback_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'shared/widgets/main_shell.dart';

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (_, __) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (_, __) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (_, __) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (_, __) => const MainShell(),
    ),
    GoRoute(
      path: '/chat',
      builder: (_, __) => const ChatScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (_, __) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/feedback',
      builder: (_, __) => const FeedbackScreen(showScaffold: true),
    ),
    GoRoute(
      path: '/demo-expired',
      builder: (_, __) => const DemoExpiredScreen(),
    ),
  ],
);
