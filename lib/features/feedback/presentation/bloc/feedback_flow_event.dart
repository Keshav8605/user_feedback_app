part of 'feedback_flow_bloc.dart';

/// Base class for all feedback flow events.
sealed class FeedbackFlowEvent extends Equatable {
  const FeedbackFlowEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when user details are saved/submitted on Step 1.
final class UserDetailsSubmitted extends FeedbackFlowEvent {
  /// Creates a [UserDetailsSubmitted] event.
  const UserDetailsSubmitted({
    required this.name,
    required this.email,
    this.phone,
  });

  /// Reporter full name.
  final String name;

  /// Reporter email address.
  final String email;

  /// Optional reporter phone number.
  final String? phone;

  @override
  List<Object?> get props => [name, email, phone];
}

/// Dispatched when bug title/description changes or is submitted on Step 2.
final class BugDescriptionSubmitted extends FeedbackFlowEvent {
  /// Creates a [BugDescriptionSubmitted] event.
  const BugDescriptionSubmitted({
    required this.bugTitle,
    required this.bugDescription,
  });

  /// Short issue title.
  final String bugTitle;

  /// Detailed issue description.
  final String bugDescription;

  @override
  List<Object?> get props => [bugTitle, bugDescription];
}

/// Dispatched when a media item is attached on Step 3.
final class MediaAdded extends FeedbackFlowEvent {
  /// Creates a [MediaAdded] event.
  const MediaAdded(this.item);

  /// Attached media item.
  final PendingMediaItem item;

  @override
  List<Object?> get props => [item];
}

/// Dispatched when an attached media item is removed by [id].
final class MediaRemoved extends FeedbackFlowEvent {
  /// Creates a [MediaRemoved] event.
  const MediaRemoved(this.id);

  /// Identifier of the media item to remove.
  final String id;

  @override
  List<Object?> get props => [id];
}

/// Dispatched when the user submits the complete feedback report on Step 3.
final class FeedbackSubmitted extends FeedbackFlowEvent {
  /// Creates a [FeedbackSubmitted] event.
  const FeedbackSubmitted({
    required this.ownerUid,
    required this.ownerDisplayName,
    required this.ownerEmail,
  });

  /// Firebase UID of the authenticated device owner.
  final String ownerUid;

  /// Display name of the authenticated device owner.
  final String ownerDisplayName;

  /// Email of the authenticated device owner.
  final String ownerEmail;

  @override
  List<Object?> get props => [ownerUid, ownerDisplayName, ownerEmail];
}

/// Dispatched on ThankYou redirect/manual reset to start a fresh entry.
final class FlowReset extends FeedbackFlowEvent {
  /// Creates a [FlowReset] event.
  const FlowReset();
}
