import 'package:material_ui/material_ui.dart';

/// Application theme configuration (Material 3).
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  );
}
