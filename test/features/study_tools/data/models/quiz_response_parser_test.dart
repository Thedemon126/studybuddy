import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/models/quiz_response_parser.dart';

Map<String, Object?> questionMap({
  String question = 'Question?',
  List<Object?>? options,
  Object? correctIndex = 0,
  String explanation = 'Because.',
}) => {
  'question': question,
  'options': options ?? ['A', 'B', 'C', 'D'],
  'correctIndex': correctIndex,
  'explanation': explanation,
};

String quizPayload(List<Object?> questions) =>
    jsonEncode({'questions': questions});

void main() {
  final parser = QuizResponseParser();

  List<Object?> validQuestions() => List.generate(
    AiConfig.quizSize,
    (index) => questionMap(
      question: 'Question ${index + 1}?',
      correctIndex: index % 4,
    ),
  );

  void expectInvalid(String response) {
    expect(
      () => parser.parse(response),
      throwsA(
        isA<AiFailure>().having(
          (failure) => failure.message,
          'message',
          "AI couldn't generate this. Try again.",
        ),
      ),
    );
  }

  group('QuizResponseParser.parse', () {
    test('parses a valid response into five QuizQuestions', () {
      final result = parser.parse(quizPayload(validQuestions()));

      expect(result, hasLength(AiConfig.quizSize));
      expect(result.first.question, 'Question 1?');
      expect(result.first.options, ['A', 'B', 'C', 'D']);
      expect(result.first.correctIndex, 0);
      expect(result.first.explanation, 'Because.');
      expect(result.last.question, 'Question 5?');
    });

    test('throws AiFailure for malformed JSON', () {
      expectInvalid('not json');
      expectInvalid(jsonEncode({'not_questions': []}));
    });

    test('throws AiFailure for the wrong number of questions', () {
      expectInvalid(quizPayload([]));
      expectInvalid(quizPayload(validQuestions().sublist(0, 4)));
      expectInvalid(quizPayload([...validQuestions(), questionMap()]));
    });

    test('throws AiFailure when options are invalid', () {
      expectInvalid(
        quizPayload([
          questionMap(options: ['A', 'B', 'C']),
          ...validQuestions().sublist(1),
        ]),
      );
      expectInvalid(
        quizPayload([
          questionMap(options: ['A', '', 'C', 'D']),
          ...validQuestions().sublist(1),
        ]),
      );
      expectInvalid(
        quizPayload([
          questionMap(options: ['A', 'A', 'C', 'D']),
          ...validQuestions().sublist(1),
        ]),
      );
    });

    test('throws AiFailure when correctIndex is invalid', () {
      for (final index in [-1, 4, '0']) {
        expectInvalid(
          quizPayload([
            questionMap(correctIndex: index),
            ...validQuestions().sublist(1),
          ]),
        );
      }
    });

    test('throws AiFailure for empty question or explanation', () {
      expectInvalid(
        quizPayload([
          questionMap(question: '   '),
          ...validQuestions().sublist(1),
        ]),
      );
      expectInvalid(
        quizPayload([
          questionMap(explanation: ''),
          ...validQuestions().sublist(1),
        ]),
      );
    });
  });
}
