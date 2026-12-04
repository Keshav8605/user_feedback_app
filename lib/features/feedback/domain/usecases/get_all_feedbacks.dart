import '../../../../core/utils/result.dart';
import '../entities/feedback.dart';
import '../repositories/feedback_repository.dart';

/// Use case to retrieve all stored feedback entries.
class GetAllFeedbacks {
  /// Creates a [GetAllFeedbacks] use case.
  const GetAllFeedbacks(this._repository);

  final FeedbackRepository _repository;

  /// Returns all stored [Feedback] entries, newest first.
  FutureEither<List<Feedback>> call() => _repository.getAllFeedbacks();
}
