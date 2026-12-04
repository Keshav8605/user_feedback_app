import '../../../../core/utils/result.dart';
import '../entities/auth_user.dart';

/// Contract for authenticating the device owner.
abstract interface class AuthRepository {
  /// Initiates interactive Google Sign-In and authenticates with Firebase.
  FutureEither<AuthUser> signInWithGoogle();

  /// Signs out from both Firebase and Google Sign-In.
  FutureEither<void> signOut();

  /// Stream of authentication state changes (`null` when signed out).
  Stream<AuthUser?> get authStateChanges;

  /// Returns the currently authenticated user, or `null` if signed out.
  AuthUser? get currentUser;
}
