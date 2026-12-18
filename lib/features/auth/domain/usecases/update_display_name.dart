import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

/// Updates the current user's display name.
class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call(String displayName) async {
    final nameError = AuthValidators.validateName(displayName);
    if (nameError != null) throw ValidationFailure(nameError);

    return _repository.updateDisplayName(displayName.trim());
  }
}
