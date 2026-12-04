import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/auth_user.dart';

/// Remote data source wrapping [FirebaseAuth] and [GoogleSignIn] (v7+ API).
class FirebaseAuthDataSource {
  /// Creates a [FirebaseAuthDataSource].
  FirebaseAuthDataSource({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    String? serverClientId,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _serverClientId =
           serverClientId ??
           const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final String _serverClientId;
  Future<void>? _initFuture;

  Future<void> _ensureInitialized() {
    return _initFuture ??= _googleSignIn.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );
  }

  /// Stream of [AuthUser] mapped from Firebase Auth state changes.
  Stream<AuthUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map(_mapFirebaseUser);
  }

  /// Returns the current [AuthUser] if signed in, otherwise `null`.
  AuthUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  /// Performs interactive Google Sign-In and exchanges credentials with Firebase.
  Future<AuthUser> signInWithGoogle() async {
    try {
      await _ensureInitialized();
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure(
          'Missing Google ID token. Please verify Firebase OAuth setup.',
          code: 'missing-id-token',
        );
      }

      String? accessToken;
      try {
        final authorization = await account.authorizationClient
            .authorizationForScopes(['email', 'profile']);
        accessToken = authorization?.accessToken;
      } catch (e) {
        // Access token is optional when idToken is present; log and continue.
        appLogger.w('Optional scope authorization skipped: $e');
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final mapped = _mapFirebaseUser(userCredential.user);
      if (mapped == null) {
        throw const AuthFailure(
          AppStrings.authGenericError,
          code: 'null-firebase-user',
        );
      }
      return mapped;
    } on AuthFailure {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw const AuthFailure(
          AppStrings.authCancelled,
          code: 'cancelled',
          isCancelled: true,
        );
      }
      throw AuthFailure(
        e.description ?? AppStrings.authGenericError,
        code: e.code.name,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthCode(e), code: e.code);
    } catch (e, st) {
      appLogger.e('Unexpected Google sign-in error', error: e, stackTrace: st);
      throw const AuthFailure(AppStrings.authGenericError);
    }
  }

  /// Signs out from Firebase and Google Sign-In.
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthCode(e), code: e.code);
    } catch (e, st) {
      appLogger.e('Sign-out failed', error: e, stackTrace: st);
      throw const AuthFailure('Failed to sign out. Please try again.');
    }
  }

  AuthUser? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  String _mapFirebaseAuthCode(FirebaseAuthException e) {
    return switch (e.code) {
      'account-exists-with-different-credential' =>
        'An account already exists with a different sign-in method.',
      'invalid-credential' =>
        'The Google sign-in credential is invalid or expired.',
      'user-disabled' => 'This account has been disabled.',
      'network-request-failed' =>
        'Network error. Please check your internet connection.',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      _ => e.message ?? AppStrings.authGenericError,
    };
  }
}
