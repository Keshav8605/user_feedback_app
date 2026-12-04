import '../../../../core/utils/result.dart';
import '../entities/feedback.dart';
import '../repositories/feedback_repository.dart';

/// Use case to submit and persist a feedback report with its media.
class SubmitFeedback {
  /// Creates a [SubmitFeedback] use case.
  const SubmitFeedback(this._repository);

  final FeedbackRepository _repository;

  /// Persists [feedback] under the authenticated device owner.
  FutureEither<void> call({
    required Feedback feedback,
    required String ownerDisplayName,
    required String ownerEmail,
  }) {
    return _repository.submitFeedback(
      feedback: feedback,
      ownerDisplayName: ownerDisplayName,
      ownerEmail: ownerEmail,
    );
  }
}
