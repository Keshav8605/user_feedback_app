/// Centralized, l10n-ready string constants for the application.
abstract final class AppStrings {
  /// Application display name.
  static const String appName = 'BugPulse';

  /// Short tagline shown on the login screen.
  static const String appTagline =
      'Capture crisp bug reports, attach media, and export effortlessly.';

  /// Sub-caption for device-owner authentication requirement.
  static const String authOwnerNotice = 'Authorized device owner access only';

  /// Google Sign-In button label.
  static const String continueWithGoogle = 'Continue with Google';

  /// Generic loading label.
  static const String loading = 'Please wait...';

  /// Sign out action label.
  static const String signOut = 'Sign out';

  /// Sign out confirmation dialog title.
  static const String signOutConfirmTitle = 'Sign out?';

  /// Sign out confirmation dialog body.
  static const String signOutConfirmMessage =
      'You will need to sign in again with your Google account to collect feedback.';

  /// Cancel button label.
  static const String cancel = 'Cancel';

  /// Confirm button label.
  static const String confirm = 'Confirm';

  /// Default fallback user display name.
  static const String defaultUserName = 'Device Owner';

  /// Step progress label format helper.
  static String stepOf(int current, int total) => 'Step $current of $total';

  /// Route titles.
  static const String userDetailsTitle = 'User Details';

  /// User details subtitle.
  static const String userDetailsSubtitle =
      'Verify or update the reporter contact information.';

  /// Full name field label.
  static const String fullNameLabel = 'Full Name';

  /// Full name field hint.
  static const String fullNameHint = 'Enter your full name';

  /// Email field label.
  static const String emailLabel = 'Email Address';

  /// Email field hint.
  static const String emailHint = 'name@example.com';

  /// Phone field label.
  static const String phoneLabel = 'Phone Number (Optional)';

  /// Phone field hint.
  static const String phoneHint = '+1 555 000 0000';

  /// Bug description screen title.
  static const String bugDescriptionTitle = 'Bug Description';

  /// Bug description subtitle.
  static const String bugDescriptionSubtitle =
      'Tell us what happened and how to reproduce the issue.';

  /// Bug title field label.
  static const String bugTitleLabel = 'Issue Title';

  /// Bug title field hint.
  static const String bugTitleHint = 'Short summary of the bug';

  /// Bug details field label.
  static const String bugDetailsLabel = 'Detailed Description';

  /// Bug details field hint.
  static const String bugDetailsHint =
      'Describe steps to reproduce, expected vs actual behavior...';

  /// Media collection screen title.
  static const String mediaCollectionTitle = 'Attach Media';

  /// Media collection subtitle.
  static const String mediaCollectionSubtitle =
      'Optionally attach screenshots, photos, or short screen recordings.';

  /// Add media button label.
  static const String addMedia = 'Add Media';

  /// Submit feedback button label.
  static const String submitFeedback = 'Submit Feedback';

  /// Pick image from gallery option.
  static const String pickImageGallery = 'Photo from Gallery';

  /// Capture photo from camera option.
  static const String takePhotoCamera = 'Take Photo';

  /// Pick video from gallery option.
  static const String pickVideoGallery = 'Video from Gallery';

  /// Record video from camera option.
  static const String recordVideoCamera = 'Record Video';

  /// Empty media state title.
  static const String noMediaTitle = 'No media attached yet';

  /// Empty media state hint.
  static String mediaLimitsHint(int maxCount, int maxMb) =>
      'Up to $maxCount files, max ${maxMb}MB each (optional)';

  /// Thank you screen title.
  static const String thankYouTitle = 'Thank You!';

  /// Thank you headline.
  static const String thankYouHeadline = 'Feedback Submitted';

  /// Thank you body message.
  static const String thankYouMessage =
      'Your bug report has been saved securely on this device.';

  /// Countdown label before auto-redirect.
  static String redirectingIn(int seconds) =>
      'Starting next entry in ${seconds}s...';

  /// Manual button to start another entry immediately.
  static const String submitAnother = 'Submit Another Report';

  /// Next button label.
  static const String next = 'Continue';

  /// Back button label.
  static const String back = 'Back';

  /// Discard changes dialog title.
  static const String discardTitle = 'Discard current report?';

  /// Discard changes dialog message.
  static const String discardMessage =
      'Unsaved details and attachments for this report will be cleared.';

  /// Discard confirm button.
  static const String discard = 'Discard';

  /// Permission denied message.
  static const String permissionDenied =
      'Permission denied. Please allow access in Settings to attach media.';

  /// Open settings label.
  static const String openSettings = 'Open Settings';

  /// Export CSV action tooltip/label.
  static const String exportCsv = 'Export CSV';

  /// Empty export message.
  static const String exportEmptyMessage = 'No feedback entries to export yet.';

  /// Export success title.
  static const String exportSuccessTitle = 'CSV Exported';

  /// Export success body prefix.
  static String exportSavedTo(String location) => 'Saved to $location';

  /// Dismiss button label.
  static const String done = 'Done';

  /// Semantic label for owner account menu.
  static String accountMenuSemantics(String account) =>
      'Account menu for $account';

  /// Semantic label for removing a media item.
  static String removeMediaSemantics(String fileName) => 'Remove $fileName';

  /// Validation error when name is empty.
  static const String nameRequired = 'Full name is required.';

  /// Validation error when name is too short.
  static const String nameTooShort = 'Name must be at least 2 characters.';

  /// Validation error when email is empty.
  static const String emailRequired = 'Email address is required.';

  /// Validation error when email format is invalid.
  static const String emailInvalid = 'Enter a valid email address.';

  /// Validation error when phone format is invalid.
  static const String phoneInvalid = 'Enter a valid phone number.';

  /// Validation error when bug title is empty.
  static const String bugTitleRequired = 'Issue title is required.';

  /// Validation error when bug title is too short.
  static const String bugTitleTooShort = 'Title must be at least 5 characters.';

  /// Validation error when bug title exceeds max length.
  static const String bugTitleTooLong = 'Title cannot exceed 100 characters.';

  /// Validation error when bug description is empty.
  static const String bugDescriptionRequired =
      'Detailed description is required.';

  /// Validation error when bug description is too short.
  static const String bugDescriptionTooShort =
      'Description must be at least 20 characters.';

  /// Validation error when bug description exceeds max length.
  static const String bugDescriptionTooLong =
      'Description cannot exceed 1000 characters.';

  /// Startup failure screen title.
  static const String startupErrorTitle = 'Unable to Start App';

  /// Retry button label.
  static const String retry = 'Retry';

  /// Auth error fallback message.
  static const String authGenericError =
      'Unable to sign in with Google. Please try again.';

  /// Auth cancelled message.
  static const String authCancelled = 'Google Sign-In was cancelled.';
}
