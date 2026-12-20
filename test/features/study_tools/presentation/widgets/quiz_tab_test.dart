import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/quiz_tab.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late MockGenerateQuiz generateQuiz;
  late QuizCubit cubit;

  final note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'x' * 250,
  );
  final questions = List.generate(
    5,
    (index) => QuizQuestion(
      question: 'Question ${index + 1}?',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 0,
      explanation: 'Because A.',
    ),
  );

  setUp(() {
    generateQuiz = MockGenerateQuiz();
    cubit = QuizCubit(generateQuiz);
  });

  tearDown(() => cubit.close());

  Widget buildSubject(Note? subjectNote) => BlocProvider<QuizCubit>.value(
    value: cubit,
    child: MaterialApp(
      home: Scaffold(body: QuizTab(note: subjectNote)),
    ),
  );

  Future<void> generateQuizFor(Note subjectNote) async {
    when(() => generateQuiz(subjectNote)).thenAnswer((_) async => questions);
    await cubit.generate(subjectNote);
  }

  testWidgets('shows a disabled Generate button and hint for a short note', (
    tester,
  ) async {
    const shortNote = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'Short',
      content: 'Too short',
    );

    await tester.pumpWidget(buildSubject(shortNote));

    expect(find.text(QuizTab.shortNoteHint), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate quiz'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the current question with four options', (tester) async {
    await generateQuizFor(note);

    await tester.pumpWidget(buildSubject(note));

    expect(find.text('Question 1 / 5'), findsOneWidget);
    expect(find.text('Question 1?'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNWidgets(4));
  });

  testWidgets('shows right/wrong and the explanation after answering', (
    tester,
  ) async {
    await generateQuizFor(note);
    await tester.pumpWidget(buildSubject(note));

    await tester.tap(find.widgetWithText(OutlinedButton, 'B'));
    await tester.pump();

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Because A.'), findsOneWidget);
  });

  testWidgets('shows an error and Retry when generation fails', (tester) async {
    when(() => generateQuiz(note))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
    await cubit.generate(note);

    await tester.pumpWidget(buildSubject(note));

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
  });

  testWidgets('shows the final score and quiz actions', (tester) async {
    await generateQuizFor(note);
    for (var i = 0; i < 5; i++) {
      cubit.answer(0);
      cubit.next();
    }

    await tester.pumpWidget(buildSubject(note));

    expect(find.textContaining('5 / 5'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Retry same quiz'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'New quiz'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry same quiz'));
    await tester.pump();

    expect(find.text('Question 1 / 5'), findsOneWidget);
  });
}
