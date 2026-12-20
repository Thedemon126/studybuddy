import 'dart:convert';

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

class FakeStructuredGenerator {
  FakeStructuredGenerator(this._respond);

  final String Function(List<String> parts, GenerationConfig config) _respond;
  final List<String> modelNames = <String>[];
  final List<List<String>> prompts = <List<String>>[];
  final List<GenerationConfig> configs = <GenerationConfig>[];

  AiStructuredGenerator call(String modelName) {
    modelNames.add(modelName);
    return (parts, config) async {
      final captured = List<String>.unmodifiable(parts);
      prompts.add(captured);
      configs.add(config);
      return _respond(captured, config);
    };
  }
}

String validQuizResponse() => jsonEncode({
  'questions': List.generate(
    AiConfig.quizSize,
    (index) => {
      'question': 'Question ${index + 1}?',
      'options': ['A', 'B', 'C', 'D'],
      'correctIndex': index % 4,
      'explanation': 'Because A.',
    },
  ),
});

String validFlashcardsResponse() => jsonEncode({
  'flashcards': List.generate(
    AiConfig.flashcardCount,
    (index) => {'front': 'Front ${index + 1}', 'back': 'Back ${index + 1}'},
  ),
});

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

  group('StudyAiRepositoryImpl.generateQuiz', () {
    test('returns a validated quiz using structured output', () async {
      final generator = FakeStructuredGenerator((_, _) => validQuizResponse());
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      final questions = await repository.generateQuiz(note);

      expect(questions, hasLength(AiConfig.quizSize));
      expect(questions.first.question, 'Question 1?');
      expect(generator.modelNames, <String>[AiConfig.modelName]);
      expect(generator.configs, hasLength(1));
      expect(generator.configs.single.responseMimeType, 'application/json');
      expect(generator.configs.single.responseSchema, isNotNull);
    });

    test('quiz schema constrains counts and correct answer bounds', () async {
      final generator = FakeStructuredGenerator((_, _) => validQuizResponse());
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await repository.generateQuiz(note);

      final schema = generator.configs.single.responseSchema!.toJson();
      final rootProperties = schema['properties'] as Map<String, Object>;
      final questions = rootProperties['questions'] as Map<String, Object>;
      expect(questions['minItems'], AiConfig.quizSize);
      expect(questions['maxItems'], AiConfig.quizSize);

      final questionProperties =
          (questions['items'] as Map<String, Object>)['properties']
              as Map<String, Object>;
      final options = questionProperties['options'] as Map<String, Object>;
      expect(options['minItems'], 4);
      expect(options['maxItems'], 4);

      final correctIndex =
          questionProperties['correctIndex'] as Map<String, Object>;
      expect(correctIndex['minimum'], 0.0);
      expect(correctIndex['maximum'], 3.0);
    });

    test('sends only the note title and content as note data', () async {
      final generator = FakeStructuredGenerator((_, _) => validQuizResponse());
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await repository.generateQuiz(note);

      final parts = generator.prompts.single;
      expect(parts[1], contains('Note title: TCP'));
      expect(parts[1], contains('Note content:\nReliable transport'));
      expect(parts[1], isNot(contains('note-id')));
      expect(parts[1], isNot(contains('subject-id')));
      expect(parts[1], isNot(contains('old summary')));
      expect(parts[1], isNot(contains('2026')));
    });

    test('throws AiFailure for an invalid response', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => jsonEncode({'questions': []}),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await expectLater(
        repository.generateQuiz(note),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.message,
            'message',
            "AI couldn't generate this. Try again.",
          ),
        ),
      );
    });

    test('maps quota errors to the busy message', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => throw FirebaseAIException('QUOTA_EXCEEDED'),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await expectLater(
        repository.generateQuiz(note),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.message,
            'message',
            'AI is busy right now. Try again later.',
          ),
        ),
      );
    });

    test('maps HTTP 429 errors to the rate-limit message', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => throw FirebaseAIException('HTTP 429: Too Many Requests'),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await expectLater(
        repository.generateQuiz(note),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.message,
            'message',
            'Too many requests, wait a minute and try again.',
          ),
        ),
      );
    });
  });

  group('StudyAiRepositoryImpl.generateFlashcards', () {
    test('returns a validated deck using structured output', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => validFlashcardsResponse(),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      final flashcards = await repository.generateFlashcards(note);

      expect(flashcards, hasLength(AiConfig.flashcardCount));
      expect(flashcards.first.front, 'Front 1');
      expect(generator.modelNames, <String>[AiConfig.modelName]);
      expect(generator.configs, hasLength(1));
      expect(generator.configs.single.responseMimeType, 'application/json');
      expect(generator.configs.single.responseSchema, isNotNull);
    });

    test('sends only the note title and content as note data', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => validFlashcardsResponse(),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await repository.generateFlashcards(note);

      final parts = generator.prompts.single;
      expect(parts[1], contains('Note title: TCP'));
      expect(parts[1], contains('Note content:\nReliable transport'));
      expect(parts[1], isNot(contains('note-id')));
      expect(parts[1], isNot(contains('subject-id')));
      expect(parts[1], isNot(contains('old summary')));
      expect(parts[1], isNot(contains('2026')));
    });

    test('throws AiFailure for an invalid response', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => jsonEncode({'flashcards': []}),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await expectLater(
        repository.generateFlashcards(note),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.message,
            'message',
            "AI couldn't generate this. Try again.",
          ),
        ),
      );
    });

    test('maps quota errors to the busy message', () async {
      final generator = FakeStructuredGenerator(
        (_, _) => throw FirebaseAIException('QUOTA_EXCEEDED'),
      );
      final repository = StudyAiRepositoryImpl(
        structuredGeneratorFactory: generator.call,
      );

      await expectLater(
        repository.generateFlashcards(note),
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
