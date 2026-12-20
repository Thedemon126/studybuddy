import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_page.dart';

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  late MockSummaryCubit cubit;
  late MockQuizCubit quizCubit;
  late MockFlashcardsCubit flashcardsCubit;

  setUp(() async {
    await sl.reset();
    cubit = MockSummaryCubit();
    quizCubit = MockQuizCubit();
    flashcardsCubit = MockFlashcardsCubit();
    when(
      () => cubit.load(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(() => cubit.generate()).thenAnswer((_) async {});
    whenListen(
      quizCubit,
      const Stream<QuizState>.empty(),
      initialState: const QuizState(),
    );
    whenListen(
      flashcardsCubit,
      const Stream<FlashcardsState>.empty(),
      initialState: const FlashcardsState(),
    );
    sl.registerFactory<SummaryCubit>(() => cubit);
    sl.registerFactory<QuizCubit>(() => quizCubit);
    sl.registerFactory<FlashcardsCubit>(() => flashcardsCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() => const MaterialApp(
    home: StudyHubPage(subjectId: 'sub-1', noteId: 'n-1'),
  );

  testWidgets('shows the note title and three study tabs without generating', (
    tester,
  ) async {
    final note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'TCP Notes',
      content: 'x' * 250,
    );
    whenListen(
      cubit,
      const Stream<SummaryState>.empty(),
      initialState: SummaryState(status: SummaryStatus.success, note: note),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('TCP Notes'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Flashcards'), findsOneWidget);
    verify(() => cubit.load(subjectId: 'sub-1', noteId: 'n-1')).called(1);
    verifyNever(() => cubit.generate());
    verifyNever(() => quizCubit.generate(note));
    verifyNever(() => flashcardsCubit.generate(note));
  });

  testWidgets('disables every Generate button for a short note', (
    tester,
  ) async {
    const note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'Short',
      content: 'Too short',
    );
    whenListen(
      cubit,
      const Stream<SummaryState>.empty(),
      initialState: const SummaryState(
        status: SummaryStatus.success,
        note: note,
      ),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    FilledButton button(String label) =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

    expect(button('Generate summary').onPressed, isNull);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(button('Generate quiz').onPressed, isNull);

    await tester.tap(find.text('Flashcards'));
    await tester.pumpAndSettle();
    expect(button('Generate flashcards').onPressed, isNull);
  });
}
