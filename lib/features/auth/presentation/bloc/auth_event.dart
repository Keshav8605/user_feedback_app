part of 'auth_bloc.dart';

/// Base class for all authentication events.
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched on app startup to check current user and subscribe to auth stream.
final class AuthStarted extends AuthEvent {
  /// Creates an [AuthStarted] event.
  const AuthStarted();
}

/// Dispatched when the user taps "Continue with Google".
final class AuthSignInRequested extends AuthEvent {
  /// Creates an [AuthSignInRequested] event.
  const AuthSignInRequested();
}

/// Dispatched when the user confirms sign-out.
final class AuthSignOutRequested extends AuthEvent {
  /// Creates an [AuthSignOutRequested] event.
  const AuthSignOutRequested();
}

/// Internal event dispatched whenever the auth stream emits a user change.
final class AuthUserChanged extends AuthEvent {
  /// Creates an [AuthUserChanged] event.
  const AuthUserChanged(this.user);

  /// The updated authenticated user, or `null` if signed out.
  final AuthUser? user;

  @override
  List<Object?> get props => [user];
}
