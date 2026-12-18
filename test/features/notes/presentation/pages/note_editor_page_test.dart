import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/note_editor_page.dart';

class MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

void main() {
  late MockNoteEditorCubit cubit;
  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
  );

  setUp(() async {
    await sl.reset();
    cubit = MockNoteEditorCubit();
    when(
      () => cubit.start(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => cubit.onChanged(
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenReturn(null);
    sl.registerFactory<NoteEditorCubit>(() => cubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders loading indicator when loading an existing note', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<NoteEditorState>.empty(),
      initialState: const NoteEditorState(status: NoteEditorStatus.loading),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: NoteEditorPage(subjectId: 'sub-1', noteId: 'n-1'),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders deleted message when note is not found', (tester) async {
    whenListen(
      cubit,
      const Stream<NoteEditorState>.empty(),
      initialState: const NoteEditorState(
        status: NoteEditorStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: NoteEditorPage(subjectId: 'sub-1', noteId: 'missing'),
      ),
    );

    expect(find.text('This note was deleted'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Back to notes'), findsOneWidget);
  });

  testWidgets('hides Study and Delete actions when creating a new note', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<NoteEditorState>.empty(),
      initialState: const NoteEditorState(status: NoteEditorStatus.ready),
    );

    await tester.pumpWidget(
      const MaterialApp(home: NoteEditorPage(subjectId: 'sub-1')),
    );

    expect(find.byTooltip('Study'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.text('0/20000'), findsOneWidget);
  });

  testWidgets('shows Study and Delete actions when editing an existing note', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<NoteEditorState>.empty(),
      initialState: const NoteEditorState(
        status: NoteEditorStatus.ready,
        note: note,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: NoteEditorPage(subjectId: 'sub-1', noteId: 'n-1'),
      ),
    );

    expect(find.byTooltip('Study'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });
}
