import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case to observe authentication state changes.
class WatchAuthState {
  /// Creates a [WatchAuthState] use case.
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  /// Returns a stream of [AuthUser] updates.
  Stream<AuthUser?> call() => _repository.authStateChanges;
}
