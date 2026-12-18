/// Pure-Dart validation and normalization helpers for authentication forms.
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Trims surrounding whitespace and lowercases [email].
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Validates a display name (2 to 40 characters after trimming).
  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name is required';
    if (trimmed.length < 2 || trimmed.length > 40) {
      return 'Name must be 2 to 40 characters';
    }
    return null;
  }

  /// Validates an email address after trimming.
  static String? validateEmail(String email) {
    final normalized = normalizeEmail(email);
    if (normalized.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(normalized)) return 'Enter a valid email';
    return null;
  }

  /// Validates a registration password (minimum 8 characters).
  static String? validateRegisterPassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  /// Validates a sign-in password (non-empty).
  static String? validateSignInPassword(String password) {
    if (password.isEmpty) return 'Password is required';
    return null;
  }

  /// Validates that [confirmPassword] matches [password].
  static String? validateConfirmPassword(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword.isEmpty) return 'Confirm your password';
    if (confirmPassword != password) return 'Passwords do not match';
    return null;
  }
}
