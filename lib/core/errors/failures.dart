import 'package:equatable/equatable.dart';

/// Base class for all domain and infrastructure failures in the application.
sealed class Failure extends Equatable {
  /// Creates a [Failure] with a human-readable [message].
  const Failure(this.message, {this.code});

  /// Human-readable description of what went wrong.
  final String message;

  /// Optional machine-readable error code.
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Failure occurring during authentication or session management.
final class AuthFailure extends Failure {
  /// Creates an [AuthFailure].
  const AuthFailure(super.message, {super.code, this.isCancelled = false});

  /// Whether the user intentionally cancelled the authentication flow.
  final bool isCancelled;

  @override
  List<Object?> get props => [message, code, isCancelled];
}

/// Failure occurring during local SQLite database operations.
final class DatabaseFailure extends Failure {
  /// Creates a [DatabaseFailure].
  const DatabaseFailure(super.message, {super.code});
}

/// Failure occurring during scoped storage or file system operations.
final class StorageFailure extends Failure {
  /// Creates a [StorageFailure].
  const StorageFailure(super.message, {super.code});
}

/// Failure occurring when required OS permissions are denied.
final class PermissionFailure extends Failure {
  /// Creates a [PermissionFailure].
  const PermissionFailure(
    super.message, {
    super.code,
    this.isPermanentlyDenied = false,
  });

  /// Whether the permission is permanently denied and requires app settings.
  final bool isPermanentlyDenied;

  @override
  List<Object?> get props => [message, code, isPermanentlyDenied];
}

/// Fallback failure for unexpected errors.
final class UnknownFailure extends Failure {
  /// Creates an [UnknownFailure].
  const UnknownFailure([
    super.message = 'An unexpected error occurred. Please try again.',
  ]);
}
