/// Base failure type thrown by repositories and handled by Cubits.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// User-safe error message.
  final String message;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class AiFailure extends Failure {
  const AiFailure(super.message);
}
