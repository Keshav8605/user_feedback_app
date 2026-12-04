import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case to read the synchronous current user.
class GetCurrentUser {
  /// Creates a [GetCurrentUser] use case.
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  /// Returns the current [AuthUser] or `null`.
  AuthUser? call() => _repository.currentUser;
}
