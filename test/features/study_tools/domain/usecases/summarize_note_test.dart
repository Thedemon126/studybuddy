import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late MockNotesRepository notesRepository;
  late SummarizeNote useCase;

  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
  );

  setUp(() {
    aiRepository = MockStudyAiRepository();
    notesRepository = MockNotesRepository();
    useCase = SummarizeNote(aiRepository, notesRepository);
  });

  test('generates summary and saves it to the note', () async {
    when(() => aiRepository.summarize(note))
        .thenAnswer((_) async => '  - Summary  ');
    when(
      () => notesRepository.updateSummary(
        subjectId: 'sub-1',
        noteId: 'n-1',
        summary: '- Summary',
      ),
    ).thenAnswer((_) async {});

    final result = await useCase(note);

    expect(result, '- Summary');
    verify(
      () => notesRepository.updateSummary(
        subjectId: 'sub-1',
        noteId: 'n-1',
        summary: '- Summary',
      ),
    ).called(1);
  });

  test('propagates AiFailure and does not save a summary', () async {
    when(() => aiRepository.summarize(note))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(useCase(note), throwsA(isA<AiFailure>()));
    verifyNever(
      () => notesRepository.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    );
  });

  test('treats an empty AI response as AiFailure and does not save', () async {
    when(() => aiRepository.summarize(note)).thenAnswer((_) async => '   ');

    await expectLater(useCase(note), throwsA(isA<AiFailure>()));
    verifyNever(
      () => notesRepository.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    );
  });
}
