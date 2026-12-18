import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

/// Root application widget.
class StudyBuddyApp extends StatefulWidget {
  const StudyBuddyApp({this.router, super.key});

  final GoRouter? router;

  @override
  State<StudyBuddyApp> createState() => _StudyBuddyAppState();
}

class _StudyBuddyAppState extends State<StudyBuddyApp> {
  late final GoRouter _router =
      widget.router ??
      createAppRouter(
        watchAuthState: sl<WatchAuthState>(),
        getCurrentUser: sl<GetCurrentUser>(),
      );

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyBuddy',
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
