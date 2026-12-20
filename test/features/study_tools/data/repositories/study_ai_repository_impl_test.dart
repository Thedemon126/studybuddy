import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/data/repositories/study_ai_repository_impl.dart';

class FakeGenerator {
  FakeGenerator(this._respond);

  final String Function(List<String> parts) _respond;
  final List<String> modelNames = <String>[];
  final List<List<String>> prompts = <List<String>>[];

  AiTextGenerator call(String modelName) {
    modelNames.add(modelName);
    return (parts) async {
      final captured = List<String>.unmodifiable(parts);
      prompts.add(captured);
      return _respond(captured);
    };
  }
}

void main() {
  final note = Note(
    id: 'note-id',
    subjectId: 'subject-id',
    title: 'TCP',
    content: 'Reliable transport',
    summary: 'old summary',
    summaryUpdatedAt: DateTime.utc(2026, 1, 2),
    updatedAt: DateTime.utc(2026, 1, 3),
  );

  group('StudyAiRepositoryImpl.summarize', () {
    test('returns a valid summary using the configured model', () async {
      final generator = FakeGenerator(
        (_) => '  - First point\n- Second point\n- Third point  ',
      );
      final repository = StudyAiRepositoryImpl(
        generatorFactory: generator.call,
      );

      final result = await repository.summarize(note);

      expect(result, '- First point\n- Second point\n- Third point');
      expect(generator.modelNames, <String>[AiConfig.modelName]);
      expect(generator.prompts, hasLength(1));
      expect(generator.prompts.single, hasLength(2));
    });

    test('sends only the note title and content as note data', () async {
      final generator = FakeGenerator((_) => '- One\n- Two\n- Three');
      final repository = StudyAiRepositoryImpl(
        generatorFactory: generator.call,
      );

      await repository.summarize(note);

      final parts = generator.prompts.single;
      expect(parts[1], contains('Note title: TCP'));
      expect(parts[1], contains('Note content:\nReliable transport'));
      expect(parts[1], isNot(contains('note-id')));
      expect(parts[1], isNot(contains('subject-id')));
      expect(parts[1], isNot(contains('old summary')));
      expect(parts[1], isNot(contains('2026')));
    });

    test('throws AiFailure for empty or malformed responses', () async {
      for (final response in [
        '',
        '- Only one',
        'One\nTwo\nThree',
        '- One\n- Two\n- Three\n- Four\n- Five\n- Six\n- Seven',
      ]) {
        final generator = FakeGenerator((_) => response);
        final repository = StudyAiRepositoryImpl(
          generatorFactory: generator.call,
        );

        await expectLater(
          repository.summarize(note),
          throwsA(
            isA<AiFailure>().having(
              (failure) => failure.message,
              'message',
              "AI couldn't generate this. Try again.",
            ),
          ),
        );
      }
    });

    test('maps quota errors to the busy message', () async {
      final generator = FakeGenerator(
        (_) => throw FirebaseAIException('QUOTA_EXCEEDED'),
      );
      final repository = StudyAiRepositoryImpl(
        generatorFactory: generator.call,
      );

      await expectLater(
        repository.summarize(note),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.message,
            'message',
            'AI is busy right now. Try again later.',
          ),
        ),
      );
    });
  });
}
