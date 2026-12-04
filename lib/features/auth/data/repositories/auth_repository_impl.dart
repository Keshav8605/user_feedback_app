import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

/// Concrete implementation of [AuthRepository] backed by [FirebaseAuthDataSource].
class AuthRepositoryImpl implements AuthRepository {
  /// Creates an [AuthRepositoryImpl].
  const AuthRepositoryImpl(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<AuthUser?> get authStateChanges => _dataSource.authStateChanges;

  @override
  AuthUser? get currentUser => _dataSource.currentUser;

  @override
  FutureEither<AuthUser> signInWithGoogle() async {
    try {
      final user = await _dataSource.signInWithGoogle();
      return right(user);
    } on AuthFailure catch (failure) {
      return left(failure);
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  FutureEither<void> signOut() async {
    try {
      await _dataSource.signOut();
      return right(null);
    } on AuthFailure catch (failure) {
      return left(failure);
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }
}
