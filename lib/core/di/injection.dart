import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/load_profile.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/study_tools/data/repositories/study_ai_repository_impl.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/subjects/data/repositories/subjects_repository_impl.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Registers application dependencies.
Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SubjectsRepository>(
    () => SubjectsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<NotesRepository>(
    () => NotesRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<StudyAiRepository>(() => StudyAiRepositoryImpl());

  // Use cases — Auth
  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => LoadProfile(sl()));
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdateDisplayName(sl()));

  // Use cases — Subjects
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => CreateSubject(sl()));
  sl.registerLazySingleton(() => RenameSubject(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));

  // Use cases — Notes
  sl.registerLazySingleton(() => WatchNotes(sl()));
  sl.registerLazySingleton(() => GetNote(sl()));
  sl.registerLazySingleton(() => CreateNote(sl()));
  sl.registerLazySingleton(() => UpdateNote(sl()));
  sl.registerLazySingleton(() => DeleteNote(sl()));

  // Use cases — Study tools
  sl.registerLazySingleton(() => SummarizeNote(sl(), sl()));
  sl.registerLazySingleton(() => GenerateQuiz(sl()));
  sl.registerLazySingleton(() => GenerateFlashcards(sl()));

  // Cubits — Auth
  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => RegisterCubit(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
  sl.registerFactory(() => ProfileCubit(sl(), sl(), sl()));

  // Cubits — Subjects & Notes
  sl.registerFactory(() => SubjectsCubit(sl(), sl(), sl(), sl(), sl()));
  sl.registerFactory(() => NotesCubit(sl(), sl(), sl(), sl()));
  sl.registerFactory(() => NoteEditorCubit(sl(), sl(), sl(), sl()));
  sl.registerFactory(() => SummaryCubit(sl(), sl()));
  sl.registerFactory(() => QuizCubit(sl()));
  sl.registerFactory(() => FlashcardsCubit(sl()));
}
