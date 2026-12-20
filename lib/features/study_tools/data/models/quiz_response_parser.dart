import 'dart:convert';

import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

/// Parses and validates the structured quiz response from the model.
class QuizResponseParser {
  const QuizResponseParser();

  static const int _optionCount = 4;
  static const String _errorMessage = "AI couldn't generate this. Try again.";

  List<QuizQuestion> parse(String response) {
    final Object? decoded;
    try {
      decoded = jsonDecode(response);
    } catch (_) {
      throw const AiFailure(_errorMessage);
    }

    if (decoded case {'questions': final Object? rawQuestions}) {
      if (rawQuestions is! List<Object?> ||
          rawQuestions.length != AiConfig.quizSize) {
        throw const AiFailure(_errorMessage);
      }
      final questions = <QuizQuestion>[];
      for (final rawQuestion in rawQuestions) {
        questions.add(_parseQuestion(rawQuestion));
      }
      return List<QuizQuestion>.unmodifiable(questions);
    }

    throw const AiFailure(_errorMessage);
  }

  QuizQuestion _parseQuestion(Object? rawQuestion) {
    if (rawQuestion case {
      'question': final Object? question,
      'options': final Object? rawOptions,
      'correctIndex': final Object? correctIndex,
      'explanation': final Object? explanation,
    }) {
      if (question is! String || question.trim().isEmpty) {
        throw const AiFailure(_errorMessage);
      }
      if (explanation is! String || explanation.trim().isEmpty) {
        throw const AiFailure(_errorMessage);
      }
      if (correctIndex is! int ||
          correctIndex < 0 ||
          correctIndex >= _optionCount) {
        throw const AiFailure(_errorMessage);
      }
      if (rawOptions is! List<Object?> || rawOptions.length != _optionCount) {
        throw const AiFailure(_errorMessage);
      }

      final options = <String>[];
      for (final rawOption in rawOptions) {
        if (rawOption is! String || rawOption.trim().isEmpty) {
          throw const AiFailure(_errorMessage);
        }
        final option = rawOption.trim();
        if (options.contains(option)) {
          throw const AiFailure(_errorMessage);
        }
        options.add(option);
      }

      return QuizQuestion(
        question: question.trim(),
        options: List<String>.unmodifiable(options),
        correctIndex: correctIndex,
        explanation: explanation.trim(),
      );
    }

    throw const AiFailure(_errorMessage);
  }
}
