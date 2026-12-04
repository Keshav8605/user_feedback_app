import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_service.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../mappers/feedback_mapper.dart';

/// Concrete [FeedbackRepository] delegating all persistence to [DatabaseService].
class FeedbackRepositoryImpl implements FeedbackRepository {
  /// Creates a [FeedbackRepositoryImpl].
  FeedbackRepositoryImpl(this._databaseService, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final DatabaseService _databaseService;
  final Uuid _uuid;

  @override
  FutureEither<void> submitFeedback({
    required Feedback feedback,
    required String ownerDisplayName,
    required String ownerEmail,
  }) async {
    try {
      final owner = await _databaseService.upsertUser(
        id: feedback.userId.isNotEmpty ? feedback.userId : _uuid.v4(),
        uid: feedback.submittedByUid,
        displayName: ownerDisplayName,
        email: ownerEmail,
        createdAt: feedback.createdAt,
      );

      final feedbackCompanion = FeedbackMapper.toFeedbackCompanion(
        feedback,
        resolvedUserId: owner.id,
      );
      final mediaCompanions = feedback.media
          .map(FeedbackMapper.toMediaCompanion)
          .toList();

      await _databaseService.insertFeedbackWithMedia(
        feedback: feedbackCompanion,
        media: mediaCompanions,
      );
      return right(null);
    } catch (e, st) {
      appLogger.e('Failed to submit feedback', error: e, stackTrace: st);
      return left(DatabaseFailure('Failed to save feedback: $e'));
    }
  }

  @override
  FutureEither<List<Feedback>> getAllFeedbacks() async {
    try {
      final records = await _databaseService.getAllFeedbacks();
      return right(records.map(FeedbackMapper.toEntity).toList());
    } catch (e, st) {
      appLogger.e('Failed to load feedbacks', error: e, stackTrace: st);
      return left(DatabaseFailure('Failed to load feedback entries: $e'));
    }
  }

  @override
  FutureEither<Feedback?> getFeedbackById(String id) async {
    try {
      final record = await _databaseService.getFeedbackById(id);
      return right(record != null ? FeedbackMapper.toEntity(record) : null);
    } catch (e, st) {
      appLogger.e('Failed to get feedback $id', error: e, stackTrace: st);
      return left(DatabaseFailure('Failed to load feedback entry: $e'));
    }
  }

  @override
  FutureEither<void> deleteFeedback(String id) async {
    try {
      await _databaseService.deleteFeedback(id);
      return right(null);
    } catch (e, st) {
      appLogger.e('Failed to delete feedback $id', error: e, stackTrace: st);
      return left(DatabaseFailure('Failed to delete feedback entry: $e'));
    }
  }

  @override
  FutureEither<Map<String, String>> getOwnerLabelsByUids(
    Set<String> uids,
  ) async {
    try {
      final result = <String, String>{};
      for (final uid in uids) {
        final user = await _databaseService.getUserByUid(uid);
        if (user != null) {
          final name = user.displayName.trim();
          result[uid] = name.isNotEmpty ? '$name (${user.email})' : user.email;
        }
      }
      return right(result);
    } catch (e, st) {
      appLogger.e('Failed to resolve owner labels', error: e, stackTrace: st);
      return left(DatabaseFailure('Failed to resolve device owners: $e'));
    }
  }

  @override
  Stream<int> watchFeedbackCount() => _databaseService.watchFeedbackCount();
}
