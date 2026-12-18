import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/load_profile.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

/// Handles loading, updating, and signing out from the user's profile.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._loadProfile, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final LoadProfile _loadProfile;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  /// Loads the signed-in user's profile.
  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final user = await _loadProfile();
      if (!isClosed) {
        emit(state.copyWith(status: ProfileStatus.loaded, user: user));
      }
    } on Failure catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            errorMessage: f.message,
          ),
        );
      }
    }
  }

  /// Saves a new [displayName] for the signed-in user.
  Future<void> saveDisplayName(String displayName) async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final updated = await _updateDisplayName(displayName);
      if (!isClosed) {
        emit(state.copyWith(status: ProfileStatus.saved, user: updated));
      }
    } on Failure catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            errorMessage: f.message,
          ),
        );
      }
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await _signOut();
      if (!isClosed) {
        emit(state.copyWith(status: ProfileStatus.signedOut, clearUser: true));
      }
    } on Failure catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            errorMessage: f.message,
          ),
        );
      }
    }
  }
}
