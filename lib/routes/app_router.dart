import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/applications/presentation/screens/my_applications_screen.dart';
import '../features/bookmarks/presentation/screens/bookmarks_screen.dart';
import '../features/company/presentation/screens/company_profile_screen.dart';
import '../features/home/presentation/screens/home_shell.dart';
import '../features/jobs/presentation/screens/job_detail_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/recruiter/presentation/screens/analytics_screen.dart';
import '../features/recruiter/presentation/screens/job_applicants_screen.dart';
import '../features/recruiter/presentation/screens/post_job_screen.dart';
import '../features/recruiter/presentation/screens/recruiter_dashboard_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

/// Centralized routing table. Auth state drives redirects: unauthenticated
/// users are bounced to /login, while signed-in users are kept out of the
/// auth screens. [refreshListenable] makes go_router re-evaluate redirects
/// whenever [authStateProvider] emits a new value.
final routerProvider = Provider<GoRouter>((ref) {
  final authStateAsync = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthListenable(ref),
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';
      final atSplash = state.matchedLocation == '/splash';

      if (authStateAsync.isLoading) return atSplash ? null : '/splash';

      final isAuthed = authStateAsync.value != null;

      if (!isAuthed && !loggingIn) return '/login';
      if (isAuthed && (loggingIn || atSplash)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeShell()),
      GoRoute(path: '/job/:id', builder: (context, state) => JobDetailScreen(jobId: state.pathParameters['id']!)),
      GoRoute(path: '/company/:id', builder: (context, state) => CompanyProfileScreen(companyId: state.pathParameters['id']!)),
      GoRoute(path: '/bookmarks', builder: (context, state) => const BookmarksScreen()),
      GoRoute(path: '/applications', builder: (context, state) => const MyApplicationsScreen()),
      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/profile/edit', builder: (context, state) => const EditProfileScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      GoRoute(path: '/recruiter', builder: (context, state) => const RecruiterDashboardScreen()),
      GoRoute(path: '/recruiter/post-job', builder: (context, state) => const PostJobScreen()),
      GoRoute(path: '/recruiter/analytics', builder: (context, state) => const AnalyticsScreen()),
      GoRoute(
        path: '/recruiter/job/:id/applicants',
        builder: (context, state) => JobApplicantsScreen(jobId: state.pathParameters['id']!),
      ),
    ],
  );
});

/// Bridges a Riverpod [StreamProvider] to a [Listenable] so GoRouter's
/// `refreshListenable` can react to auth-state changes.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}
