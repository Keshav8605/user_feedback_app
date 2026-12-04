import 'package:drift/drift.dart';

import 'app_database.dart';

/// Joined database record combining a [Feedback] row and its [FeedbackMediaData] rows.
class FeedbackWithMediaRecord {
  /// Creates a [FeedbackWithMediaRecord].
  const FeedbackWithMediaRecord({required this.feedback, required this.media});

  /// The parent feedback row.
  final Feedback feedback;

  /// All media rows associated with [feedback].
  final List<FeedbackMediaData> media;
}

/// Dedicated service layer abstracting all local SQLite database operations.
abstract interface class DatabaseService {
  /// Inserts or updates a device owner record keyed by Firebase [uid].
  Future<User> upsertUser({
    required String id,
    required String uid,
    required String displayName,
    required String email,
    required DateTime createdAt,
  });

  /// Inserts a feedback entry and its media attachments in a single transaction.
  Future<void> insertFeedbackWithMedia({
    required FeedbacksCompanion feedback,
    required List<FeedbackMediaCompanion> media,
  });

  /// Returns all feedback entries with their associated media, newest first.
  Future<List<FeedbackWithMediaRecord>> getAllFeedbacks();

  /// Returns a single feedback entry with its media by [id], or `null`.
  Future<FeedbackWithMediaRecord?> getFeedbackById(String id);

  /// Deletes a feedback entry by [id] (cascading to its media rows).
  Future<void> deleteFeedback(String id);

  /// Returns a stored device owner by Firebase [uid], or `null`.
  Future<User?> getUserByUid(String uid);

  /// Watches the total count of stored feedback entries.
  Stream<int> watchFeedbackCount();
}

/// Drift-backed implementation of [DatabaseService].
class DriftDatabaseService implements DatabaseService {
  /// Creates a [DriftDatabaseService] wrapping [_db].
  const DriftDatabaseService(this._db);

  final AppDatabase _db;

  @override
  Future<User> upsertUser({
    required String id,
    required String uid,
    required String displayName,
    required String email,
    required DateTime createdAt,
  }) async {
    final existing = await (_db.select(
      _db.users,
    )..where((u) => u.uid.equals(uid))).getSingleOrNull();

    if (existing != null) {
      final updated = existing.copyWith(displayName: displayName, email: email);
      await (_db.update(
        _db.users,
      )..where((u) => u.id.equals(existing.id))).write(
        UsersCompanion(displayName: Value(displayName), email: Value(email)),
      );
      return updated;
    }

    final companion = UsersCompanion.insert(
      id: id,
      uid: uid,
      displayName: displayName,
      email: email,
      createdAt: createdAt,
    );
    await _db.into(_db.users).insert(companion);
    return (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingle();
  }

  @override
  Future<void> insertFeedbackWithMedia({
    required FeedbacksCompanion feedback,
    required List<FeedbackMediaCompanion> media,
  }) async {
    await _db.transaction(() async {
      await _db.into(_db.feedbacks).insert(feedback);
      if (media.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(_db.feedbackMedia, media);
        });
      }
    });
  }

  @override
  Future<List<FeedbackWithMediaRecord>> getAllFeedbacks() async {
    final rows = await (_db.select(
      _db.feedbacks,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

    if (rows.isEmpty) return const [];

    final mediaRows = await _db.select(_db.feedbackMedia).get();
    final mediaByFeedback = <String, List<FeedbackMediaData>>{};
    for (final item in mediaRows) {
      mediaByFeedback.putIfAbsent(item.feedbackId, () => []).add(item);
    }

    return rows
        .map(
          (row) => FeedbackWithMediaRecord(
            feedback: row,
            media: mediaByFeedback[row.id] ?? const [],
          ),
        )
        .toList();
  }

  @override
  Future<FeedbackWithMediaRecord?> getFeedbackById(String id) async {
    final row = await (_db.select(
      _db.feedbacks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;

    final media = await (_db.select(
      _db.feedbackMedia,
    )..where((m) => m.feedbackId.equals(id))).get();

    return FeedbackWithMediaRecord(feedback: row, media: media);
  }

  @override
  Future<void> deleteFeedback(String id) async {
    await (_db.delete(_db.feedbacks)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<User?> getUserByUid(String uid) {
    return (_db.select(
      _db.users,
    )..where((u) => u.uid.equals(uid))).getSingleOrNull();
  }

  @override
  Stream<int> watchFeedbackCount() {
    final countExp = _db.feedbacks.id.count();
    final query = _db.selectOnly(_db.feedbacks)..addColumns([countExp]);
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }
}
