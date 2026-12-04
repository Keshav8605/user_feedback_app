import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case to sign out the authenticated device owner.
class SignOut {
  /// Creates a [SignOut] use case.
  const SignOut(this._repository);

  final AuthRepository _repository;

  /// Executes sign-out.
  FutureEither<void> call() => _repository.signOut();
}
