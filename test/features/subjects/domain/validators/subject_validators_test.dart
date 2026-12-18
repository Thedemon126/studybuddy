import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

void main() {
  group('SubjectValidators.validateName', () {
    test('returns error when name is empty or whitespace', () {
      expect(SubjectValidators.validateName(''), isNotNull);
      expect(SubjectValidators.validateName('   '), isNotNull);
    });

    test('returns error when trimmed name exceeds 40 characters', () {
      expect(SubjectValidators.validateName('a' * 41), isNotNull);
    });

    test('returns null for valid name with 1 to 40 chars', () {
      expect(SubjectValidators.validateName('A'), isNull);
      expect(SubjectValidators.validateName('  Networks  '), isNull);
      expect(SubjectValidators.validateName('a' * 40), isNull);
    });
  });

  group('SubjectValidators.validateColor', () {
    test('palette contains exactly 8 colors', () {
      expect(SubjectValidators.palette.length, 8);
      expect(SubjectValidators.palette.toSet().length, 8);
    });

    test('returns null for a color in the palette', () {
      for (final color in SubjectValidators.palette) {
        expect(SubjectValidators.validateColor(color), isNull);
      }
    });

    test('returns error for a color not in the palette', () {
      expect(SubjectValidators.validateColor(0xFF123456), isNotNull);
    });
  });
}
