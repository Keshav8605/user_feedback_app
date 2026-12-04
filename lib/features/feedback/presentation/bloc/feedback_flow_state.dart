part of 'feedback_flow_bloc.dart';

/// Submission lifecycle status for [FeedbackFlowState].
enum FeedbackFlowStatus {
  /// Idle / editing state.
  idle,

  /// Persisting media and database records.
  submitting,

  /// Feedback successfully saved.
  success,

  /// Submission failed with an error message.
  failure,
}

/// Draft reporter details collected in Step 1.
class UserDetailsData extends Equatable {
  /// Creates a [UserDetailsData].
  const UserDetailsData({this.name = '', this.email = '', this.phone});

  /// Reporter full name.
  final String name;

  /// Reporter email address.
  final String email;

  /// Optional reporter phone number.
  final String? phone;

  /// Whether any field has been populated.
  bool get isNotEmpty =>
      name.trim().isNotEmpty ||
      email.trim().isNotEmpty ||
      (phone?.trim().isNotEmpty ?? false);

  @override
  List<Object?> get props => [name, email, phone];
}

/// Draft bug details collected in Step 2.
class BugDescriptionData extends Equatable {
  /// Creates a [BugDescriptionData].
  const BugDescriptionData({this.bugTitle = '', this.bugDescription = ''});

  /// Short bug title.
  final String bugTitle;

  /// Detailed bug description.
  final String bugDescription;

  /// Whether either field has content.
  bool get isNotEmpty =>
      bugTitle.trim().isNotEmpty || bugDescription.trim().isNotEmpty;

  @override
  List<Object?> get props => [bugTitle, bugDescription];
}

/// Unsubmitted media attachment held in BLoC state during Step 3.
class PendingMediaItem extends Equatable {
  /// Creates a [PendingMediaItem].
  const PendingMediaItem({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.mimeType,
    required this.mediaType,
    required this.sizeBytes,
  });

  /// Unique attachment identifier.
  final String id;

  /// Temporary/picked file path.
  final String filePath;

  /// File display name.
  final String fileName;

  /// MIME type string.
  final String mimeType;

  /// Media kind ([MediaType.image] or [MediaType.video]).
  final MediaType mediaType;

  /// File size in bytes.
  final int sizeBytes;

  @override
  List<Object?> get props => [
    id,
    filePath,
    fileName,
    mimeType,
    mediaType,
    sizeBytes,
  ];
}

/// Immutable state for the 3-step feedback collection flow.
class FeedbackFlowState extends Equatable {
  /// Creates a [FeedbackFlowState].
  const FeedbackFlowState({
    this.userDetails = const UserDetailsData(),
    this.bugDescription = const BugDescriptionData(),
    this.mediaList = const [],
    this.status = FeedbackFlowStatus.idle,
    this.failureMessage,
  });

  /// Step 1 reporter details.
  final UserDetailsData userDetails;

  /// Step 2 bug title and description.
  final BugDescriptionData bugDescription;

  /// Step 3 attached media items.
  final List<PendingMediaItem> mediaList;

  /// Current submission status.
  final FeedbackFlowStatus status;

  /// Error message when [status] is [FeedbackFlowStatus.failure].
  final String? failureMessage;

  /// Whether the user has entered bug data or attached media that would be lost.
  bool get hasUnsavedProgress =>
      bugDescription.isNotEmpty || mediaList.isNotEmpty;

  /// Returns a copy with updated fields.
  FeedbackFlowState copyWith({
    UserDetailsData? userDetails,
    BugDescriptionData? bugDescription,
    List<PendingMediaItem>? mediaList,
    FeedbackFlowStatus? status,
    String? failureMessage,
    bool clearFailure = false,
  }) {
    return FeedbackFlowState(
      userDetails: userDetails ?? this.userDetails,
      bugDescription: bugDescription ?? this.bugDescription,
      mediaList: mediaList ?? this.mediaList,
      status: status ?? this.status,
      failureMessage: clearFailure
          ? null
          : (failureMessage ?? this.failureMessage),
    );
  }

  @override
  List<Object?> get props => [
    userDetails,
    bugDescription,
    mediaList,
    status,
    failureMessage,
  ];
}
