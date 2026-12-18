import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

/// Status of the profile screen.
enum ProfileStatus {
  initial,
  loading,
  loaded,
  saving,
  saved,
  signedOut,
  failure,
}

/// Immutable state for [ProfileCubit].
class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.errorMessage,
  });

  final ProfileStatus status;
  final AppUser? user;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    bool clearUser = false,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
