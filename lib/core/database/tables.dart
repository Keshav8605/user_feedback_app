import 'package:drift/drift.dart';

/// Local table storing authenticated device owners.
class Users extends Table {
  /// Primary key UUID.
  TextColumn get id => text()();

  /// Unique Firebase Auth UID.
  TextColumn get uid => text().unique()();

  /// User display name.
  TextColumn get displayName => text()();

  /// User email address.
  TextColumn get email => text()();

  /// Creation timestamp.
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local table storing submitted bug/feedback entries.
@TableIndex(name: 'idx_feedbacks_user_id', columns: {#userId})
@TableIndex(name: 'idx_feedbacks_submitted_by_uid', columns: {#submittedByUid})
@TableIndex(name: 'idx_feedbacks_created_at', columns: {#createdAt})
class Feedbacks extends Table {
  /// Primary key UUID.
  TextColumn get id => text()();

  /// Foreign key referencing [Users.id].
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  /// Reporter name entered on the User Details screen.
  TextColumn get name => text()();

  /// Reporter email entered on the User Details screen.
  TextColumn get email => text()();

  /// Optional reporter phone number.
  TextColumn get phone => text().nullable()();

  /// Short bug/issue title.
  TextColumn get bugTitle => text()();

  /// Detailed bug/issue description.
  TextColumn get bugDescription => text()();

  /// Submission timestamp.
  DateTimeColumn get createdAt => dateTime()();

  /// Firebase UID of the authenticated device owner who collected the entry.
  TextColumn get submittedByUid => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local table storing media attachments linked to a [Feedbacks] row.
@TableIndex(name: 'idx_feedback_media_feedback_id', columns: {#feedbackId})
class FeedbackMedia extends Table {
  /// Primary key UUID.
  TextColumn get id => text()();

  /// Foreign key referencing [Feedbacks.id] with cascade delete.
  TextColumn get feedbackId =>
      text().references(Feedbacks, #id, onDelete: KeyAction.cascade)();

  /// Local file path or fallback path.
  TextColumn get filePath => text()();

  /// Human-readable relative path (e.g. `Download/FeedbackApp/media/<name>`).
  TextColumn get relativePath => text().nullable()();

  /// Android MediaStore content URI when saved to scoped storage.
  TextColumn get contentUri => text().nullable()();

  /// Original or generated file name.
  TextColumn get fileName => text()();

  /// MIME type (e.g. `image/jpeg`, `video/mp4`).
  TextColumn get mimeType => text()();

  /// Media kind (`image` or `video`).
  TextColumn get mediaType => text()();

  /// File size in bytes.
  IntColumn get sizeBytes => integer()();

  /// Attachment creation timestamp.
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
