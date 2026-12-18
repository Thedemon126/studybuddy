import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('normalizeEmail trims whitespace and lowercases input', () {
      expect(
        AuthValidators.normalizeEmail('  Alice.Smith@Example.EDU  '),
        'alice.smith@example.edu',
      );
    });

    test('validateName returns error when shorter than 2 trimmed chars', () {
      expect(AuthValidators.validateName(' '), isNotNull);
      expect(AuthValidators.validateName(' A '), isNotNull);
    });

    test('validateName returns error when longer than 40 trimmed chars', () {
      final tooLong = 'a' * 41;
      expect(AuthValidators.validateName(tooLong), isNotNull);
    });

    test('validateName returns null for 2 to 40 trimmed chars', () {
      expect(AuthValidators.validateName('  Al  '), isNull);
      expect(AuthValidators.validateName('a' * 40), isNull);
    });

    test('validateEmail returns error for invalid or empty emails', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
      expect(AuthValidators.validateEmail('user@domain'), isNotNull);
    });

    test(
      'validateEmail returns null for valid email with surrounding spaces',
      () {
        expect(AuthValidators.validateEmail('  student@univ.edu '), isNull);
      },
    );

    test('validateRegisterPassword requires at least 8 characters', () {
      expect(AuthValidators.validateRegisterPassword(''), isNotNull);
      expect(AuthValidators.validateRegisterPassword('1234567'), isNotNull);
      expect(AuthValidators.validateRegisterPassword('12345678'), isNull);
    });

    test('validateSignInPassword requires non-empty password', () {
      expect(AuthValidators.validateSignInPassword(''), isNotNull);
      expect(AuthValidators.validateSignInPassword('secret'), isNull);
    });

    test('validateConfirmPassword checks match with password', () {
      expect(
        AuthValidators.validateConfirmPassword('password1', ''),
        isNotNull,
      );
      expect(
        AuthValidators.validateConfirmPassword('password1', 'password2'),
        isNotNull,
      );
      expect(
        AuthValidators.validateConfirmPassword('password1', 'password1'),
        isNull,
      );
    });
  });
}
