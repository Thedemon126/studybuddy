import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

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

/// Application router with placeholder routes.
// TODO: Wire auth redirect and refreshListenable once the auth feature is built.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.subjects,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (_, _) => const _PlaceholderPage(title: 'Login'),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (_, _) => const _PlaceholderPage(title: 'Register'),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (_, _) => const _PlaceholderPage(title: 'Forgot Password'),
    ),
    GoRoute(
      path: AppRoutes.subjects,
      builder: (_, _) => const _PlaceholderPage(title: 'Subjects'),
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
    GoRoute(
      path: AppRoutes.profile,
      builder: (_, _) => const _PlaceholderPage(title: 'Profile'),
    ),
  ],
);

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
