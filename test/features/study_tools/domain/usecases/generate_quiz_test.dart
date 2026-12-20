import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late MockStudyAiRepository repository;
  late GenerateQuiz useCase;

  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
  );
  const questions = [
    QuizQuestion(
      question: 'What does TCP provide?',
      options: ['Reliability', 'Speed', 'Anonymity', 'Caching'],
      correctIndex: 0,
      explanation: 'TCP provides reliable delivery.',
    ),
  ];

  setUp(() {
    repository = MockStudyAiRepository();
    useCase = GenerateQuiz(repository);
  });

  test('delegates quiz generation to the repository', () async {
    when(() => repository.generateQuiz(note))
        .thenAnswer((_) async => questions);

    final result = await useCase(note);

    expect(result, questions);
    verify(() => repository.generateQuiz(note)).called(1);
  });

  test('propagates AiFailure', () async {
    when(() => repository.generateQuiz(note))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(useCase(note), throwsA(isA<AiFailure>()));
  });
}
