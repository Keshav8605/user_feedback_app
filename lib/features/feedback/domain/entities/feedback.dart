import 'package:equatable/equatable.dart';

import 'feedback_media.dart';

/// Pure domain entity representing a collected user feedback / bug report.
class Feedback extends Equatable {
  /// Creates a [Feedback] entity.
  const Feedback({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.bugTitle,
    required this.bugDescription,
    required this.createdAt,
    required this.submittedByUid,
    this.phone,
    this.media = const [],
  });

  /// Unique feedback identifier (UUID).
  final String id;

  /// Local database user ID of the collecting owner.
  final String userId;

  /// Reporter full name.
  final String name;

  /// Reporter email address.
  final String email;

  /// Optional reporter phone number.
  final String? phone;

  /// Concise bug/issue title.
  final String bugTitle;

  /// Detailed bug/issue description.
  final String bugDescription;

  /// Submission timestamp.
  final DateTime createdAt;

  /// Firebase UID of the authenticated device owner.
  final String submittedByUid;

  /// Attached media items.
  final List<FeedbackMedia> media;

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    email,
    phone,
    bugTitle,
    bugDescription,
    createdAt,
    submittedByUid,
    media,
  ];
}
