import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/storage/media_storage_service.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/entities/media_type.dart';
import '../../domain/usecases/submit_feedback.dart';

part 'feedback_flow_event.dart';
part 'feedback_flow_state.dart';

/// Maximum number of media attachments per feedback report.
const int kMaxMediaAttachments = 5;

/// Maximum attachment file size in megabytes.
const int kMaxMediaSizeMb = 25;

/// Coordinates state across the 3-step feedback collection flow.
class FeedbackFlowBloc extends Bloc<FeedbackFlowEvent, FeedbackFlowState> {
  /// Creates a [FeedbackFlowBloc].
  FeedbackFlowBloc({
    required SubmitFeedback submitFeedback,
    required MediaStorageService mediaStorage,
    Uuid? uuid,
  }) : _submitFeedback = submitFeedback,
       _mediaStorage = mediaStorage,
       _uuid = uuid ?? const Uuid(),
       super(const FeedbackFlowState()) {
    on<UserDetailsSubmitted>(_onUserDetailsSubmitted);
    on<BugDescriptionSubmitted>(_onBugDescriptionSubmitted);
    on<MediaAdded>(_onMediaAdded);
    on<MediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitted>(_onFeedbackSubmitted);
    on<FlowReset>(_onFlowReset);
  }

  final SubmitFeedback _submitFeedback;
  final MediaStorageService _mediaStorage;
  final Uuid _uuid;

  void _onUserDetailsSubmitted(
    UserDetailsSubmitted event,
    Emitter<FeedbackFlowState> emit,
  ) {
    final trimmedPhone = event.phone?.trim();
    emit(
      state.copyWith(
        userDetails: UserDetailsData(
          name: event.name.trim(),
          email: event.email.trim(),
          phone: (trimmedPhone == null || trimmedPhone.isEmpty)
              ? null
              : trimmedPhone,
        ),
        status: FeedbackFlowStatus.idle,
        clearFailure: true,
      ),
    );
  }

  void _onBugDescriptionSubmitted(
    BugDescriptionSubmitted event,
    Emitter<FeedbackFlowState> emit,
  ) {
    emit(
      state.copyWith(
        bugDescription: BugDescriptionData(
          bugTitle: event.bugTitle,
          bugDescription: event.bugDescription,
        ),
        status: FeedbackFlowStatus.idle,
        clearFailure: true,
      ),
    );
  }

  void _onMediaAdded(MediaAdded event, Emitter<FeedbackFlowState> emit) {
    if (state.mediaList.length >= kMaxMediaAttachments) {
      emit(
        state.copyWith(
          status: FeedbackFlowStatus.failure,
          failureMessage:
              'You can attach up to $kMaxMediaAttachments media files.',
        ),
      );
      return;
    }

    const maxBytes = kMaxMediaSizeMb * 1024 * 1024;
    if (event.item.sizeBytes > maxBytes) {
      emit(
        state.copyWith(
          status: FeedbackFlowStatus.failure,
          failureMessage:
              'Each file must be smaller than ${kMaxMediaSizeMb}MB.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        mediaList: [...state.mediaList, event.item],
        status: FeedbackFlowStatus.idle,
        clearFailure: true,
      ),
    );
  }

  void _onMediaRemoved(MediaRemoved event, Emitter<FeedbackFlowState> emit) {
    emit(
      state.copyWith(
        mediaList: state.mediaList.where((m) => m.id != event.id).toList(),
        status: FeedbackFlowStatus.idle,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onFeedbackSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackFlowState> emit,
  ) async {
    // Prevent double submission while already submitting.
    if (state.status == FeedbackFlowStatus.submitting) return;

    emit(
      state.copyWith(status: FeedbackFlowStatus.submitting, clearFailure: true),
    );

    final savedMediaList = <FeedbackMedia>[];
    final tempPathsToDelete = <String>[];

    try {
      final feedbackId = _uuid.v4();
      final now = DateTime.now();

      for (final item in state.mediaList) {
        final targetFileName = '${feedbackId}_${item.fileName}';
        final stored = await _mediaStorage.saveMedia(
          sourceFile: File(item.filePath),
          fileName: targetFileName,
          mimeType: item.mimeType,
        );
        savedMediaList.add(
          FeedbackMedia(
            id: item.id,
            feedbackId: feedbackId,
            filePath: stored.filePath,
            relativePath: stored.relativePath,
            contentUri: stored.contentUri,
            fileName: stored.savedFileName ?? item.fileName,
            mimeType: item.mimeType,
            mediaType: item.mediaType,
            sizeBytes: item.sizeBytes,
            createdAt: now,
          ),
        );
        tempPathsToDelete.add(item.filePath);
      }

      final feedback = Feedback(
        id: feedbackId,
        userId: '',
        name: state.userDetails.name.trim(),
        email: state.userDetails.email.trim(),
        phone: state.userDetails.phone,
        bugTitle: state.bugDescription.bugTitle.trim(),
        bugDescription: state.bugDescription.bugDescription.trim(),
        createdAt: now,
        submittedByUid: event.ownerUid,
        media: savedMediaList,
      );

      final result = await _submitFeedback(
        feedback: feedback,
        ownerDisplayName: event.ownerDisplayName,
        ownerEmail: event.ownerEmail,
      );

      await result.fold(
        (failure) async {
          await _rollbackSavedMedia(feedbackId, savedMediaList);
          emit(
            state.copyWith(
              status: FeedbackFlowStatus.failure,
              failureMessage: failure.message,
            ),
          );
        },
        (_) async {
          await _cleanupTempFiles(tempPathsToDelete);
          emit(
            state.copyWith(
              status: FeedbackFlowStatus.success,
              clearFailure: true,
            ),
          );
        },
      );
    } on Failure catch (failure) {
      await _rollbackSavedMedia('', savedMediaList);
      emit(
        state.copyWith(
          status: FeedbackFlowStatus.failure,
          failureMessage: failure.message,
        ),
      );
    } catch (e) {
      await _rollbackSavedMedia('', savedMediaList);
      emit(
        state.copyWith(
          status: FeedbackFlowStatus.failure,
          failureMessage: 'Failed to submit feedback: $e',
        ),
      );
    }
  }

  Future<void> _rollbackSavedMedia(
    String feedbackId,
    List<FeedbackMedia> savedMedia,
  ) async {
    final prefix = feedbackId.isNotEmpty ? '${feedbackId}_' : '';
    for (final media in savedMedia) {
      await _mediaStorage.deleteSavedMedia(
        fileName: '$prefix${media.fileName}',
        filePath: media.filePath,
      );
    }
  }

  Future<void> _cleanupTempFiles(List<String> paths) async {
    for (final path in paths) {
      try {
        final file = File(path);
        if (file.existsSync()) await file.delete();
      } catch (_) {}
    }
  }

  void _onFlowReset(FlowReset event, Emitter<FeedbackFlowState> emit) {
    emit(const FeedbackFlowState());
  }
}
