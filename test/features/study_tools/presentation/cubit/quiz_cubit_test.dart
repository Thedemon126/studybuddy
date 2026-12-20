import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late MockGenerateQuiz generateQuiz;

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
  });

  QuizCubit buildCubit() => QuizCubit(generateQuiz);

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, success]',
    build: () {
      when(() => generateQuiz(note)).thenAnswer((_) async => questions);
      return buildCubit();
    },
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const QuizState(status: QuizStatus.loading),
      QuizState(status: QuizStatus.success, questions: questions),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, failure] when AiFailure is thrown',
    build: () {
      when(() => generateQuiz(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return buildCubit();
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      QuizState(status: QuizStatus.loading),
      QuizState(
        status: QuizStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'answer scores a correct response and reveals the selection',
    build: buildCubit,
    seed: () => QuizState(status: QuizStatus.success, questions: questions),
    act: (cubit) => cubit.answer(0),
    expect: () => [
      QuizState(
        status: QuizStatus.success,
        questions: questions,
        selectedIndex: 0,
        score: 1,
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'answer does not score an incorrect response',
    build: buildCubit,
    seed: () => QuizState(status: QuizStatus.success, questions: questions),
    act: (cubit) => cubit.answer(1),
    expect: () => [
      QuizState(
        status: QuizStatus.success,
        questions: questions,
        selectedIndex: 1,
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'answer ignores a second response for the same question',
    build: buildCubit,
    seed: () => QuizState(status: QuizStatus.success, questions: questions),
    act: (cubit) {
      cubit.answer(1);
      cubit.answer(0);
    },
    expect: () => [
      QuizState(
        status: QuizStatus.success,
        questions: questions,
        selectedIndex: 1,
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'next advances to the following question',
    build: buildCubit,
    seed: () => QuizState(
      status: QuizStatus.success,
      questions: questions,
      selectedIndex: 0,
      score: 1,
    ),
    act: (cubit) => cubit.next(),
    expect: () => [
      QuizState(
        status: QuizStatus.success,
        questions: questions,
        currentIndex: 1,
        score: 1,
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'retrySame resets progress without regenerating',
    build: buildCubit,
    seed: () => QuizState(
      status: QuizStatus.success,
      questions: questions,
      currentIndex: 3,
      selectedIndex: 2,
      score: 1,
    ),
    act: (cubit) => cubit.retrySame(),
    expect: () => [QuizState(status: QuizStatus.success, questions: questions)],
    verify: (_) => verifyNever(() => generateQuiz(note)),
  );

  blocTest<QuizCubit, QuizState>(
    'newQuiz generates a fresh quiz',
    build: () {
      when(() => generateQuiz(note)).thenAnswer((_) async => questions);
      return buildCubit();
    },
    seed: () => QuizState(status: QuizStatus.success, questions: questions),
    act: (cubit) => cubit.newQuiz(note),
    expect: () => [
      const QuizState(status: QuizStatus.loading),
      QuizState(status: QuizStatus.success, questions: questions),
    ],
    verify: (_) => verify(() => generateQuiz(note)).called(1),
  );
}
