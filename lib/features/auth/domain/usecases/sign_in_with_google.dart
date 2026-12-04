import '../../../../core/utils/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case to sign in the device owner using Google Sign-In.
class SignInWithGoogle {
  /// Creates a [SignInWithGoogle] use case.
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  /// Executes Google Sign-In.
  FutureEither<AuthUser> call() => _repository.signInWithGoogle();
}
