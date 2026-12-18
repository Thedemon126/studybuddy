import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

/// Route path constants for the application.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String subjectNotes = '/subjects/:subjectId';
  static const String noteNew = '/subjects/:subjectId/notes/new';
  static const String noteEditor = '/subjects/:subjectId/notes/:noteId';
  static const String studyHub = '/subjects/:subjectId/notes/:noteId/study';
  static const String profile = '/profile';
}

/// Adapts a broadcast or single-subscription [Stream] into a [Listenable] for [GoRouter].
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Creates the application [GoRouter] wired to auth state redirects.
GoRouter createAppRouter({
  required WatchAuthState watchAuthState,
  required GetCurrentUser getCurrentUser,
  String initialLocation = AppRoutes.subjects,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: GoRouterRefreshStream(watchAuthState()),
    redirect: (_, state) {
      final isSignedIn = getCurrentUser() != null;
      final location = state.matchedLocation;
      final isAuthRoute =
          location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword;

      if (!isSignedIn && !isAuthRoute) {
        return AppRoutes.login;
      }
      if (isSignedIn &&
          (location == AppRoutes.login || location == AppRoutes.register)) {
        return AppRoutes.subjects;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.subjects,
        builder: (context, _) => _PlaceholderPage(
          title: 'Subjects',
          actions: [
            IconButton(
              tooltip: 'Profile',
              icon: const Icon(Icons.person_outline),
              onPressed: () => context.push(AppRoutes.profile),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.subjectNotes,
        builder: (_, state) => _PlaceholderPage(
          title: 'Subject Notes (${state.pathParameters['subjectId']})',
        ),
      ),
      GoRoute(
        path: AppRoutes.noteNew,
        builder: (_, state) => _PlaceholderPage(
          title: 'New Note (${state.pathParameters['subjectId']})',
        ),
      ),
      GoRoute(
        path: AppRoutes.noteEditor,
        builder: (_, state) => _PlaceholderPage(
          title: 'Note Editor (${state.pathParameters['noteId']})',
        ),
      ),
      GoRoute(
        path: AppRoutes.studyHub,
        builder: (_, state) => _PlaceholderPage(
          title: 'Study Hub (${state.pathParameters['noteId']})',
        ),
      ),
      GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage()),
    ],
  );
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Center(child: Text(title)),
    );
  }
}
