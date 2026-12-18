import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';

/// Signs out the current user.
class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
