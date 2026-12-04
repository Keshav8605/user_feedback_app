import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:user_feedback_app/core/errors/failures.dart';
import 'package:user_feedback_app/core/storage/media_storage_service.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/feedback.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/media_type.dart';
import 'package:user_feedback_app/features/feedback/domain/usecases/submit_feedback.dart';
import 'package:user_feedback_app/features/feedback/presentation/bloc/feedback_flow_bloc.dart';

class _MockSubmitFeedback extends Mock implements SubmitFeedback {}

class _MockMediaStorageService extends Mock implements MediaStorageService {}

class _FakeFeedback extends Fake implements Feedback {}

class _FakeFile extends Fake implements File {}

void main() {
  late _MockSubmitFeedback submitFeedback;
  late _MockMediaStorageService mediaStorage;

  setUpAll(() {
    registerFallbackValue(_FakeFeedback());
    registerFallbackValue(_FakeFile());
  });

  setUp(() {
    submitFeedback = _MockSubmitFeedback();
    mediaStorage = _MockMediaStorageService();
    when(
      () => mediaStorage.deleteSavedMedia(
        fileName: any(named: 'fileName'),
        filePath: any(named: 'filePath'),
      ),
    ).thenAnswer((_) async {});
  });

  FeedbackFlowBloc buildBloc() => FeedbackFlowBloc(
    submitFeedback: submitFeedback,
    mediaStorage: mediaStorage,
  );

  const sampleMedia = PendingMediaItem(
    id: 'm-1',
    filePath: '/tmp/shot.png',
    fileName: 'shot.png',
    mimeType: 'image/png',
    mediaType: MediaType.image,
    sizeBytes: 1024,
  );

  group('FeedbackFlowBloc', () {
    test('initial state is FeedbackFlowState()', () {
      final bloc = buildBloc();
      expect(bloc.state, const FeedbackFlowState());
      bloc.close();
    });

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'UserDetailsSubmitted updates userDetails',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const UserDetailsSubmitted(
          name: ' Alice ',
          email: 'alice@example.com',
          phone: '',
        ),
      ),
      expect: () => [
        const FeedbackFlowState(
          userDetails: UserDetailsData(
            name: 'Alice',
            email: 'alice@example.com',
          ),
        ),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'BugDescriptionSubmitted updates bugDescription',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const BugDescriptionSubmitted(
          bugTitle: 'Login crash',
          bugDescription: 'Tapping sign in crashes on Android 14.',
        ),
      ),
      expect: () => [
        const FeedbackFlowState(
          bugDescription: BugDescriptionData(
            bugTitle: 'Login crash',
            bugDescription: 'Tapping sign in crashes on Android 14.',
          ),
        ),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'MediaAdded appends media and MediaRemoved removes it',
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const MediaAdded(sampleMedia))
        ..add(const MediaRemoved('m-1')),
      expect: () => [
        const FeedbackFlowState(mediaList: [sampleMedia]),
        const FeedbackFlowState(),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'MediaAdded emits failure when file exceeds size limit',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const MediaAdded(
          PendingMediaItem(
            id: 'big',
            filePath: '/tmp/big.mp4',
            fileName: 'big.mp4',
            mimeType: 'video/mp4',
            mediaType: MediaType.video,
            sizeBytes: (kMaxMediaSizeMb + 1) * 1024 * 1024,
          ),
        ),
      ),
      expect: () => [
        const FeedbackFlowState(
          status: FeedbackFlowStatus.failure,
          failureMessage:
              'Each file must be smaller than ${kMaxMediaSizeMb}MB.',
        ),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'FeedbackSubmitted persists media and emits [submitting, success]',
      setUp: () {
        when(
          () => mediaStorage.saveMedia(
            sourceFile: any(named: 'sourceFile'),
            fileName: any(named: 'fileName'),
            mimeType: any(named: 'mimeType'),
          ),
        ).thenAnswer(
          (_) async => const StoredFileResult(
            filePath: 'Downloads/FeedbackApp/media/shot.png',
            contentUri: 'content://media/external/downloads/1',
          ),
        );
        when(
          () => submitFeedback(
            feedback: any(named: 'feedback'),
            ownerDisplayName: any(named: 'ownerDisplayName'),
            ownerEmail: any(named: 'ownerEmail'),
          ),
        ).thenAnswer((_) async => right(null));
      },
      build: buildBloc,
      seed: () => const FeedbackFlowState(
        userDetails: UserDetailsData(name: 'Alice', email: 'alice@example.com'),
        bugDescription: BugDescriptionData(
          bugTitle: 'Crash',
          bugDescription: 'Detailed steps to reproduce the crash.',
        ),
        mediaList: [sampleMedia],
      ),
      act: (bloc) => bloc.add(
        const FeedbackSubmitted(
          ownerUid: 'uid-1',
          ownerDisplayName: 'Owner',
          ownerEmail: 'owner@example.com',
        ),
      ),
      expect: () => [
        isA<FeedbackFlowState>().having(
          (s) => s.status,
          'status',
          FeedbackFlowStatus.submitting,
        ),
        isA<FeedbackFlowState>().having(
          (s) => s.status,
          'status',
          FeedbackFlowStatus.success,
        ),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'FeedbackSubmitted emits failure when SubmitFeedback returns DatabaseFailure',
      setUp: () {
        when(
          () => submitFeedback(
            feedback: any(named: 'feedback'),
            ownerDisplayName: any(named: 'ownerDisplayName'),
            ownerEmail: any(named: 'ownerEmail'),
          ),
        ).thenAnswer((_) async => left(const DatabaseFailure('Disk full')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        const FeedbackSubmitted(
          ownerUid: 'uid-1',
          ownerDisplayName: 'Owner',
          ownerEmail: 'owner@example.com',
        ),
      ),
      expect: () => [
        const FeedbackFlowState(status: FeedbackFlowStatus.submitting),
        const FeedbackFlowState(
          status: FeedbackFlowStatus.failure,
          failureMessage: 'Disk full',
        ),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'FlowReset clears state back to initial',
      build: buildBloc,
      seed: () => const FeedbackFlowState(
        userDetails: UserDetailsData(name: 'Alice', email: 'alice@example.com'),
        status: FeedbackFlowStatus.success,
      ),
      act: (bloc) => bloc.add(const FlowReset()),
      expect: () => [const FeedbackFlowState()],
    );
  });
}
