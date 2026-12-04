import 'package:equatable/equatable.dart';

/// Represents the currently authenticated device owner.
class AuthUser extends Equatable {
  /// Creates an [AuthUser].
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  /// Unique Firebase user identifier.
  final String uid;

  /// User email address.
  final String email;

  /// Optional display name from Google profile.
  final String? displayName;

  /// Optional profile avatar URL.
  final String? photoUrl;

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl];
}
