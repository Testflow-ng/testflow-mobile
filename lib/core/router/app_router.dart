import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../models/subject.dart';
import '../../features/achievements/achievements_screen.dart';
import '../../features/not_found/not_found_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/auth/username_sheet_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/practice/practice_screen.dart';
import '../../features/subjects/all_subjects_screen.dart';
import '../../features/subjects/subject_sheet.dart';
import '../../features/history/history_screen.dart';
import '../../features/history/subject_history_screen.dart';
import '../../features/exam/exam_screen.dart';
import '../../features/exam/result_screen.dart';
import '../../features/leaderboard/leaderboard_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/offline_screen.dart';
import '../../features/main/main_shell.dart';
import 'tab_transition.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const usernameSetup = '/username-setup';
  static const home = '/home';
  static const practice = '/practice';
  static const history = '/history';
  static const profile = '/profile';
  static const offline = '/profile/offline';
  static const subjectSetup = '/subject-setup';
  static const allSubjects = '/subjects';
  static const mySubjects = '/my-subjects';
  static const leaderboard = '/leaderboard';
  static const achievements = '/achievements';

  static String exam(String id) => '/exam/$id';
  static String examResult(String id) => '/exam/$id/result';
  static String subjectHistory(String code) =>
      '/history/${Uri.encodeComponent(code)}';
}

const _publicPaths = {
  AppRoutes.splash,
  AppRoutes.onboarding,
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(
    authProvider.select((s) => s.status),
    (_, __) => refresh.value++,
  );
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: refresh,
    // Without this a bad deep link lands the student on GoRouter's debug page.
    errorBuilder: (context, state) => const NotFoundScreen(),
    redirect: (context, state) {
      final authStatus = ref.read(authProvider).status;
      final path = state.matchedLocation;
      final isPublic = _publicPaths.contains(path);

      if (authStatus == AuthStatus.unknown) {
        return path == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (authStatus == AuthStatus.unauthenticated && !isPublic) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: AppRoutes.usernameSetup,
        builder: (context, state) => const UsernameSheetScreen(),
      ),
      GoRoute(
        path: '/exam/:id',
        builder: (context, state) =>
            ExamScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/exam/:id/result',
        builder: (context, state) =>
            ResultScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.leaderboard,
        builder: (context, state) =>
            LeaderboardScreen(subject: state.extra as Subject),
      ),
      GoRoute(
        path: AppRoutes.offline,
        builder: (context, state) => const OfflineScreen(),
      ),
      GoRoute(
        path: AppRoutes.subjectSetup,
        builder: (context, state) => const SubjectSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.achievements,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/history/:code',
        builder: (context, state) =>
            SubjectHistoryScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(
        path: AppRoutes.mySubjects,
        builder: (context, state) => const PracticeScreen(standalone: true),
      ),
      GoRoute(
        path: AppRoutes.allSubjects,
        builder: (context, state) => const AllSubjectsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // pageBuilder, not builder: the default push transition slides in
          // from the right whichever tab you came from, so going back to Home
          // travelled the same way as leaving it. See [tabPage].
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => tabPage(state, const HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.practice,
            pageBuilder: (context, state) =>
                tabPage(state, const PracticeScreen()),
          ),
          GoRoute(
            path: AppRoutes.history,
            pageBuilder: (context, state) =>
                tabPage(state, const HistoryScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) =>
                tabPage(state, const ProfileScreen()),
          ),
        ],
      ),
    ],
  );
});
