import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/core/theme/app_theme.dart';

/// Root application widget.
class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyBuddy',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
