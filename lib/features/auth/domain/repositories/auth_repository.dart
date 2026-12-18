import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

/// Authentication and user profile contract.
abstract interface class AuthRepository {
  /// Emits the current user whenever authentication state changes.
  Stream<AppUser?> authStateChanges();

  /// Returns the currently signed-in user, or `null` if signed out.
  AppUser? get currentUser;

  /// Loads the signed-in user's profile from storage.
  Future<AppUser> loadProfile();

  /// Signs in an existing user with [email] and [password].
  Future<AppUser> signIn({required String email, required String password});

  /// Creates a new account and persists the user profile.
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Signs out the current user.
  Future<void> signOut();

  /// Sends a password reset email to [email].
  Future<void> sendPasswordReset(String email);

  /// Updates the signed-in user's display name.
  Future<AppUser> updateDisplayName(String displayName);
}
