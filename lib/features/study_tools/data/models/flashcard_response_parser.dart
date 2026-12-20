import 'dart:convert';

import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';

/// Parses and validates the structured flashcard response from the model.
class FlashcardResponseParser {
  const FlashcardResponseParser();

  static const int _maxBackWords = 30;
  static const String _errorMessage = "AI couldn't generate this. Try again.";

  List<Flashcard> parse(String response) {
    final Object? decoded;
    try {
      decoded = jsonDecode(response);
    } catch (_) {
      throw const AiFailure(_errorMessage);
    }

    if (decoded case {'flashcards': final Object? rawFlashcards}) {
      if (rawFlashcards is! List<Object?> ||
          rawFlashcards.length != AiConfig.flashcardCount) {
        throw const AiFailure(_errorMessage);
      }
      final flashcards = <Flashcard>[];
      for (final rawFlashcard in rawFlashcards) {
        flashcards.add(_parseFlashcard(rawFlashcard));
      }
      return List<Flashcard>.unmodifiable(flashcards);
    }

    throw const AiFailure(_errorMessage);
  }

  Flashcard _parseFlashcard(Object? rawFlashcard) {
    if (rawFlashcard case {
      'front': final Object? front,
      'back': final Object? back,
    }) {
      if (front is! String || front.trim().isEmpty) {
        throw const AiFailure(_errorMessage);
      }
      if (back is! String || back.trim().isEmpty) {
        throw const AiFailure(_errorMessage);
      }
      final normalizedBack = back.trim();
      final wordCount = normalizedBack.split(RegExp(r'\s+')).length;
      if (wordCount > _maxBackWords) {
        throw const AiFailure(_errorMessage);
      }

      return Flashcard(front: front.trim(), back: normalizedBack);
    }

    throw const AiFailure(_errorMessage);
  }
}
