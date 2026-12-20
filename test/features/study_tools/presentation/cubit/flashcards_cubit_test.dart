import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  late MockGenerateFlashcards generateFlashcards;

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
  });

  FlashcardsCubit buildCubit() => FlashcardsCubit(generateFlashcards);

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, success]',
    build: () {
      when(() => generateFlashcards(note)).thenAnswer((_) async => flashcards);
      return buildCubit();
    },
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.success, cards: flashcards),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, failure] when AiFailure is thrown',
    build: () {
      when(() => generateFlashcards(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return buildCubit();
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'flip shows the back of the current card',
    build: buildCubit,
    seed: () =>
        FlashcardsState(status: FlashcardsStatus.success, cards: flashcards),
    act: (cubit) => cubit.flip(),
    expect: () => [
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: flashcards,
        isFlipped: true,
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'flip shows the front again when tapped twice',
    build: buildCubit,
    seed: () => FlashcardsState(
      status: FlashcardsStatus.success,
      cards: flashcards,
      isFlipped: true,
    ),
    act: (cubit) => cubit.flip(),
    expect: () => [
      FlashcardsState(status: FlashcardsStatus.success, cards: flashcards),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'next advances and resets the flipped card',
    build: buildCubit,
    seed: () => FlashcardsState(
      status: FlashcardsStatus.success,
      cards: flashcards,
      isFlipped: true,
    ),
    act: (cubit) => cubit.next(),
    expect: () => [
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: flashcards,
        currentIndex: 1,
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'previous moves back and resets the flipped card',
    build: buildCubit,
    seed: () => FlashcardsState(
      status: FlashcardsStatus.success,
      cards: flashcards,
      currentIndex: 2,
      isFlipped: true,
    ),
    act: (cubit) => cubit.previous(),
    expect: () => [
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: flashcards,
        currentIndex: 1,
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'next does nothing on the last card',
    build: buildCubit,
    seed: () => FlashcardsState(
      status: FlashcardsStatus.success,
      cards: flashcards,
      currentIndex: flashcards.length - 1,
    ),
    act: (cubit) => cubit.next(),
    expect: () => const <FlashcardsState>[],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'previous does nothing on the first card',
    build: buildCubit,
    seed: () =>
        FlashcardsState(status: FlashcardsStatus.success, cards: flashcards),
    act: (cubit) => cubit.previous(),
    expect: () => const <FlashcardsState>[],
  );
}
