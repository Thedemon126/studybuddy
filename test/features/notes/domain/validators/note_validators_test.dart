import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/validators/note_validators.dart';

void main() {
  group('NoteValidators.validateTitle', () {
    test('returns error when title is empty or whitespace', () {
      expect(NoteValidators.validateTitle(''), isNotNull);
      expect(NoteValidators.validateTitle('   '), isNotNull);
    });

    test('returns error when trimmed title exceeds 80 characters', () {
      expect(NoteValidators.validateTitle('a' * 81), isNotNull);
    });

    test('returns null for valid title between 1 and 80 chars', () {
      expect(NoteValidators.validateTitle('A'), isNull);
      expect(NoteValidators.validateTitle('  Lecture 1  '), isNull);
      expect(NoteValidators.validateTitle('a' * 80), isNull);
    });
  });

  group('NoteValidators.validateContent', () {
    test('returns null for empty content up to 20000 characters', () {
      expect(NoteValidators.validateContent(''), isNull);
      expect(NoteValidators.validateContent('a' * 20000), isNull);
    });

    test('returns error when content exceeds 20000 characters', () {
      expect(NoteValidators.validateContent('a' * 20001), isNotNull);
    });
  });
}
