import '../../../../core/utils/result.dart';
import '../entities/feedback.dart';

/// Contract for persisting and querying user feedback entries.
abstract interface class FeedbackRepository {
  /// Persists a [feedback] entry along with its media attachments.
  FutureEither<void> submitFeedback({
    required Feedback feedback,
    required String ownerDisplayName,
    required String ownerEmail,
  });

  /// Retrieves all stored feedback entries with their media attachments.
  FutureEither<List<Feedback>> getAllFeedbacks();

  /// Retrieves a single feedback entry by [id], or `null` if not found.
  FutureEither<Feedback?> getFeedbackById(String id);

  /// Deletes a feedback entry by [id].
  FutureEither<void> deleteFeedback(String id);

  /// Resolves formatted owner labels (`Display Name (email)`) for [uids].
  FutureEither<Map<String, String>> getOwnerLabelsByUids(Set<String> uids);

  /// Watches the total number of stored feedback entries.
  Stream<int> watchFeedbackCount();
}
