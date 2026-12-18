import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/app.dart';
import 'package:studybuddy/core/di/injection.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO: Pass options: DefaultFirebaseOptions.currentPlatform after running `flutterfire configure`.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // TODO: Activate Firebase App Check once `flutterfire configure` is complete.
  await initDependencies();
  runApp(const StudyBuddyApp());
}
