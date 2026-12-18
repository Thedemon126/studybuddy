import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/subject_notes_page.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

void main() {
  late MockNotesCubit cubit;
  const subject = Subject(
    id: 'sub-1',
    name: 'Networks',
    colorValue: 0xFF3F51B5,
  );

  setUp(() async {
    await sl.reset();
    cubit = MockNotesCubit();
    when(
      () => cubit.start('sub-1', initialSubject: any(named: 'initialSubject')),
    ).thenAnswer((_) async {});
    sl.registerFactory<NotesCubit>(() => cubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildApp() => const MaterialApp(
    home: SubjectNotesPage(subjectId: 'sub-1', initialSubject: subject),
  );

  testWidgets('renders loading indicator when loading', (tester) async {
    whenListen(
      cubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(
        status: NotesStatus.loading,
        subject: subject,
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders empty state with New note button', (tester) async {
    whenListen(
      cubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(
        status: NotesStatus.success,
        subject: subject,
        hasLoaded: true,
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(find.widgetWithText(FilledButton, 'New note'), findsOneWidget);
  });

  testWidgets('renders error state with Retry button on initial failure', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(
        status: NotesStatus.failure,
        subject: subject,
        errorMessage: 'No connection.',
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(find.text('No connection.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
  });

  testWidgets('renders note title, preview, and date', (tester) async {
    final note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'TCP Handshake',
      content: 'SYN, SYN-ACK, ACK sequence for reliable connections.',
      updatedAt: DateTime(2026, 3, 15),
    );
    whenListen(
      cubit,
      const Stream<NotesState>.empty(),
      initialState: NotesState(
        status: NotesStatus.success,
        subject: subject,
        notes: [note],
        hasLoaded: true,
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(find.text('Networks'), findsOneWidget);
    expect(find.text('TCP Handshake'), findsOneWidget);
    expect(
      find.text('SYN, SYN-ACK, ACK sequence for reliable connections.'),
      findsOneWidget,
    );
    expect(find.text('2026-03-15'), findsOneWidget);
  });
}
