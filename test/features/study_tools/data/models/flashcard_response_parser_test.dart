import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/ai/ai_config.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/models/flashcard_response_parser.dart';

Map<String, Object?> cardMap({
  Object? front = 'Front',
  Object? back = 'Back',
}) => {'front': front, 'back': back};

String deckPayload(List<Object?> flashcards) =>
    jsonEncode({'flashcards': flashcards});

void main() {
  final parser = FlashcardResponseParser();

  List<Object?> validCards() => List.generate(
    AiConfig.flashcardCount,
    (index) => cardMap(front: 'Front ${index + 1}', back: 'Back ${index + 1}'),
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

  group('FlashcardResponseParser.parse', () {
    test('parses a valid response into eight Flashcards', () {
      final result = parser.parse(deckPayload(validCards()));

      expect(result, hasLength(AiConfig.flashcardCount));
      expect(result.first.front, 'Front 1');
      expect(result.first.back, 'Back 1');
      expect(result.last.front, 'Front 8');
      expect(result.last.back, 'Back 8');
    });

    test('throws AiFailure for malformed JSON or the wrong root key', () {
      expectInvalid('not json');
      expectInvalid(jsonEncode({'cards': []}));
    });

    test('throws AiFailure for the wrong number of cards', () {
      expectInvalid(deckPayload([]));
      expectInvalid(deckPayload(validCards().sublist(0, 7)));
      expectInvalid(deckPayload([...validCards(), cardMap()]));
    });

    test('throws AiFailure when front or back is invalid', () {
      expectInvalid(
        deckPayload([cardMap(front: ''), ...validCards().sublist(1)]),
      );
      expectInvalid(
        deckPayload([cardMap(back: ''), ...validCards().sublist(1)]),
      );
      expectInvalid(
        deckPayload([cardMap(front: 1), ...validCards().sublist(1)]),
      );
      expectInvalid(
        deckPayload([cardMap(back: 1), ...validCards().sublist(1)]),
      );
      expectInvalid(
        deckPayload([
          {'front': 'Only front'},
          ...validCards().sublist(1),
        ]),
      );
    });

    test('throws AiFailure when the back is longer than 30 words', () {
      final longBack = List.filled(31, 'word').join(' ');

      expectInvalid(
        deckPayload([cardMap(back: longBack), ...validCards().sublist(1)]),
      );
    });

    test(
      'throws AiFailure for one invalid card in an otherwise valid deck',
      () {
        final cards = validCards();
        cards[7] = cardMap(front: 'Front 8', back: '');

        expectInvalid(deckPayload(cards));
      },
    );
  });
}
