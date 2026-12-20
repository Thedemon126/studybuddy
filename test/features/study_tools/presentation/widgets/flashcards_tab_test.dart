import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  late MockGenerateFlashcards generateFlashcards;
  late FlashcardsCubit cubit;

  final note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'x' * 250,
  );
  final flashcards = List.generate(
    8,
    (index) =>
        Flashcard(front: 'Front ${index + 1}', back: 'Back ${index + 1}'),
  );

  setUp(() {
    generateFlashcards = MockGenerateFlashcards();
    cubit = FlashcardsCubit(generateFlashcards);
  });

  tearDown(() => cubit.close());

  Widget buildSubject(Note? subjectNote) => BlocProvider<FlashcardsCubit>.value(
    value: cubit,
    child: MaterialApp(
      home: Scaffold(body: FlashcardsTab(note: subjectNote)),
    ),
  );

  Future<void> generateCardsFor(Note subjectNote) async {
    when(() => generateFlashcards(subjectNote))
        .thenAnswer((_) async => flashcards);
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

    expect(find.text(FlashcardsTab.shortNoteHint), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate flashcards'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shows a loading state while generating', (tester) async {
    final completer = Completer<List<Flashcard>>();
    when(() => generateFlashcards(note)).thenAnswer((_) => completer.future);
    final generation = cubit.generate(note);

    await tester.pumpWidget(buildSubject(note));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Generating flashcards...'), findsOneWidget);

    completer.complete(flashcards);
    await generation;
    await tester.pumpAndSettle();
  });

  testWidgets('shows the first card front and a counter', (tester) async {
    await generateCardsFor(note);

    await tester.pumpWidget(buildSubject(note));

    expect(find.text('Front 1'), findsOneWidget);
    expect(find.text('1 / 8'), findsOneWidget);
    expect(find.text('Back 1'), findsNothing);
  });

  testWidgets('tapping the card flips it to the back', (tester) async {
    await generateCardsFor(note);
    await tester.pumpWidget(buildSubject(note));

    await tester.tap(find.byKey(const Key('flashcard-card')));
    await tester.pumpAndSettle();

    expect(find.text('Back 1'), findsOneWidget);
    expect(find.text('Front 1'), findsNothing);
  });

  testWidgets('swiping left moves to the next card', (tester) async {
    await generateCardsFor(note);
    await tester.pumpWidget(buildSubject(note));

    await tester.fling(
      find.byKey(const Key('flashcard-card')),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text('2 / 8'), findsOneWidget);
    expect(find.text('Front 2'), findsOneWidget);
  });

  testWidgets('Previous returns to the earlier card', (tester) async {
    await generateCardsFor(note);
    await tester.pumpWidget(buildSubject(note));

    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Previous'));
    await tester.pump();

    expect(find.text('1 / 8'), findsOneWidget);
    expect(find.text('Front 1'), findsOneWidget);
  });

  testWidgets('shows an error and Retry when generation fails', (tester) async {
    when(() => generateFlashcards(note))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
    await cubit.generate(note);

    await tester.pumpWidget(buildSubject(note));

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
  });
}
