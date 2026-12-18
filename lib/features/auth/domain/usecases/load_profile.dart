import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';

/// Loads the signed-in user's profile.
class LoadProfile {
  const LoadProfile(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call() => _repository.loadProfile();
}
