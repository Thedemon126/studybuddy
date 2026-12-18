import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

/// Sends a password-reset email.
class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) async {
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);

    return _repository.sendPasswordReset(AuthValidators.normalizeEmail(email));
  }
}
