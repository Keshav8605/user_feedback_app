import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/database_service.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/entities/media_type.dart';

/// Maps between Drift database rows/companions and domain [Feedback] entities.
abstract final class FeedbackMapper {
  /// Converts a joined [FeedbackWithMediaRecord] into a domain [Feedback].
  static Feedback toEntity(FeedbackWithMediaRecord record) {
    final row = record.feedback;
    return Feedback(
      id: row.id,
      userId: row.userId,
      name: row.name,
      email: row.email,
      phone: row.phone,
      bugTitle: row.bugTitle,
      bugDescription: row.bugDescription,
      createdAt: row.createdAt,
      submittedByUid: row.submittedByUid,
      media: record.media.map(_mediaToEntity).toList(),
    );
  }

  static FeedbackMedia _mediaToEntity(db.FeedbackMediaData row) {
    return FeedbackMedia(
      id: row.id,
      feedbackId: row.feedbackId,
      filePath: row.filePath,
      relativePath: row.relativePath,
      contentUri: row.contentUri,
      fileName: row.fileName,
      mimeType: row.mimeType,
      mediaType: MediaType.fromString(row.mediaType),
      sizeBytes: row.sizeBytes,
      createdAt: row.createdAt,
    );
  }

  /// Converts a domain [Feedback] to a Drift [db.FeedbacksCompanion].
  static db.FeedbacksCompanion toFeedbackCompanion(
    Feedback entity, {
    required String resolvedUserId,
  }) {
    return db.FeedbacksCompanion.insert(
      id: entity.id,
      userId: resolvedUserId,
      name: entity.name,
      email: entity.email,
      phone: Value(entity.phone),
      bugTitle: entity.bugTitle,
      bugDescription: entity.bugDescription,
      createdAt: entity.createdAt,
      submittedByUid: entity.submittedByUid,
    );
  }

  /// Converts a domain [FeedbackMedia] to a Drift [db.FeedbackMediaCompanion].
  static db.FeedbackMediaCompanion toMediaCompanion(FeedbackMedia media) {
    return db.FeedbackMediaCompanion.insert(
      id: media.id,
      feedbackId: media.feedbackId,
      filePath: media.filePath,
      relativePath: Value(media.relativePath),
      contentUri: Value(media.contentUri),
      fileName: media.fileName,
      mimeType: media.mimeType,
      mediaType: media.mediaType.name,
      sizeBytes: media.sizeBytes,
      createdAt: media.createdAt,
    );
  }
}
