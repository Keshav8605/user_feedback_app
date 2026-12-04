import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_feedback_app/core/database/app_database.dart'
    hide Feedback;
import 'package:user_feedback_app/core/database/database_service.dart';
import 'package:user_feedback_app/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/feedback.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/feedback_media.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/media_type.dart';

void main() {
  late AppDatabase db;
  late DatabaseService databaseService;
  late FeedbackRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    databaseService = DriftDatabaseService(db);
    repository = FeedbackRepositoryImpl(databaseService);
  });

  tearDown(() async {
    await db.close();
  });

  Feedback buildFeedback({
    required String id,
    required DateTime createdAt,
    List<FeedbackMedia> media = const [],
  }) {
    return Feedback(
      id: id,
      userId: 'user-1',
      name: 'Alice Tester',
      email: 'alice@example.com',
      phone: '+15551234567',
      bugTitle: 'Crash on checkout',
      bugDescription: 'App crashes when tapping Pay Now.',
      createdAt: createdAt,
      submittedByUid: 'firebase-uid-1',
      media: media,
    );
  }

  group('FeedbackRepositoryImpl (in-memory Drift)', () {
    test(
      'submitFeedback persists feedback and media, then getAllFeedbacks returns it',
      () async {
        final now = DateTime(2026, 12, 4, 15);
        final media = [
          FeedbackMedia(
            id: 'media-1',
            feedbackId: 'fb-1',
            filePath: 'Download/FeedbackApp/media/shot1 (1).png',
            relativePath: 'Download/FeedbackApp/media/shot1 (1).png',
            contentUri: 'content://media/external/downloads/101',
            fileName: 'shot1 (1).png',
            mimeType: 'image/png',
            mediaType: MediaType.image,
            sizeBytes: 2048,
            createdAt: now,
          ),
        ];
        final feedback = buildFeedback(
          id: 'fb-1',
          createdAt: now,
          media: media,
        );

        final submitResult = await repository.submitFeedback(
          feedback: feedback,
          ownerDisplayName: 'Device Owner',
          ownerEmail: 'owner@example.com',
        );
        expect(submitResult.isRight(), isTrue);

        final listResult = await repository.getAllFeedbacks();
        listResult.fold((failure) => fail('Expected Right, got $failure'), (
          items,
        ) {
          expect(items, hasLength(1));
          expect(items.first.id, 'fb-1');
          expect(items.first.name, 'Alice Tester');
          expect(items.first.submittedByUid, 'firebase-uid-1');
          expect(items.first.media, hasLength(1));
          expect(items.first.media.first.mediaType, MediaType.image);
          expect(
            items.first.media.first.relativePath,
            'Download/FeedbackApp/media/shot1 (1).png',
          );
          expect(items.first.media.first.fileName, 'shot1 (1).png');
          expect(
            items.first.media.first.contentUri,
            'content://media/external/downloads/101',
          );
        });
      },
    );

    test('getFeedbackById returns matching item or null', () async {
      final now = DateTime(2026, 12, 4, 15, 5);
      await repository.submitFeedback(
        feedback: buildFeedback(id: 'fb-2', createdAt: now),
        ownerDisplayName: 'Owner',
        ownerEmail: 'owner@example.com',
      );

      final found = await repository.getFeedbackById('fb-2');
      expect(found.getOrElse((_) => null)?.id, 'fb-2');

      final missing = await repository.getFeedbackById('non-existent');
      expect(missing.getOrElse((_) => null), isNull);
    });

    test(
      'deleteFeedback removes feedback and cascades media deletion',
      () async {
        final now = DateTime(2026, 12, 4, 15, 10);
        final feedback = buildFeedback(
          id: 'fb-3',
          createdAt: now,
          media: [
            FeedbackMedia(
              id: 'media-3',
              feedbackId: 'fb-3',
              filePath: '/tmp/clip.mp4',
              fileName: 'clip.mp4',
              mimeType: 'video/mp4',
              mediaType: MediaType.video,
              sizeBytes: 4096,
              createdAt: now,
            ),
          ],
        );

        await repository.submitFeedback(
          feedback: feedback,
          ownerDisplayName: 'Owner',
          ownerEmail: 'owner@example.com',
        );

        final deleteResult = await repository.deleteFeedback('fb-3');
        expect(deleteResult.isRight(), isTrue);

        final all = await repository.getAllFeedbacks();
        expect(all.getOrElse((_) => []), isEmpty);

        final remainingMedia = await db.select(db.feedbackMedia).get();
        expect(remainingMedia, isEmpty);
      },
    );

    test('watchFeedbackCount emits updated counts', () async {
      final counts = <int>[];
      final sub = repository.watchFeedbackCount().listen(counts.add);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await repository.submitFeedback(
        feedback: buildFeedback(id: 'fb-4', createdAt: DateTime(2026, 12, 4)),
        ownerDisplayName: 'Owner',
        ownerEmail: 'owner@example.com',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(counts, containsAllInOrder([0, 1]));
      await sub.cancel();
    });
  });
}
