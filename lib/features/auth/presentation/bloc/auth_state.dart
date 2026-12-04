part of 'auth_bloc.dart';

/// Base class for all authentication states.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before [AuthStarted] is processed.
final class AuthInitial extends AuthState {
  /// Creates an [AuthInitial] state.
  const AuthInitial();
}

/// State emitted while signing in or signing out.
final class AuthLoading extends AuthState {
  /// Creates an [AuthLoading] state.
  const AuthLoading();
}

/// State emitted when a device owner is authenticated.
final class Authenticated extends AuthState {
  /// Creates an [Authenticated] state for [user].
  const Authenticated(this.user);

  /// Currently authenticated device owner.
  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

/// State emitted when no user is signed in.
final class Unauthenticated extends AuthState {
  /// Creates an [Unauthenticated] state.
  const Unauthenticated();
}

/// State emitted when authentication fails with a user-visible [message].
final class AuthFailureState extends AuthState {
  /// Creates an [AuthFailureState].
  const AuthFailureState(this.message);

  /// Error message to display in the UI.
  final String message;

  @override
  List<Object?> get props => [message];
}
