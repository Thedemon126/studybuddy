import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late MockStudyAiRepository repository;
  late GenerateFlashcards useCase;

  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
  );
  const flashcards = [
    Flashcard(front: 'What is TCP?', back: 'A reliable transport protocol.'),
    Flashcard(front: 'Which layer?', back: 'Transport layer.'),
  ];

  setUp(() {
    repository = MockStudyAiRepository();
    useCase = GenerateFlashcards(repository);
  });

  test('delegates flashcard generation to the repository', () async {
    when(() => repository.generateFlashcards(note))
        .thenAnswer((_) async => flashcards);

    final result = await useCase(note);

    expect(result, flashcards);
    verify(() => repository.generateFlashcards(note)).called(1);
  });

  test('propagates AiFailure', () async {
    when(() => repository.generateFlashcards(note))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(useCase(note), throwsA(isA<AiFailure>()));
  });
}
