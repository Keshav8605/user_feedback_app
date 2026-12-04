import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/storage/media_storage_service.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import '../../data/services/csv_export_service.dart';

/// Use case to export all stored feedback entries to a CSV file in Downloads.
class ExportFeedbackCsv {
  /// Creates an [ExportFeedbackCsv] use case.
  const ExportFeedbackCsv({
    required FeedbackRepository feedbackRepository,
    required CsvExportService csvExportService,
    required MediaStorageService mediaStorageService,
    AuthRepository? authRepository,
  }) : _feedbackRepository = feedbackRepository,
       _csvExportService = csvExportService,
       _mediaStorageService = mediaStorageService,
       _authRepository = authRepository;

  final FeedbackRepository _feedbackRepository;
  final CsvExportService _csvExportService;
  final MediaStorageService _mediaStorageService;
  final AuthRepository? _authRepository;

  /// Exports all feedback rows to CSV; returns `null` when there is no data.
  FutureEither<StoredFileResult?> call() async {
    final feedbacksResult = await _feedbackRepository.getAllFeedbacks();
    return feedbacksResult.fold(left, (feedbacks) async {
      if (feedbacks.isEmpty) {
        return right(null);
      }
      try {
        final uids = feedbacks.map((f) => f.submittedByUid).toSet();
        final ownersResult = await _feedbackRepository.getOwnerLabelsByUids(
          uids,
        );
        final ownerLabelsByUid = ownersResult.getOrElse((_) => const {});

        final currentUser = _authRepository?.currentUser;
        final fallbackLabel = currentUser == null
            ? null
            : (currentUser.displayName != null &&
                  currentUser.displayName!.trim().isNotEmpty)
            ? '${currentUser.displayName!.trim()} (${currentUser.email})'
            : currentUser.email;

        final csvContent = await _csvExportService.generateCsv(
          feedbacks,
          ownerLabelsByUid: ownerLabelsByUid,
          fallbackOwnerUid: currentUser?.uid,
          fallbackOwnerLabel: fallbackLabel,
        );
        final fileName = _csvExportService.buildFileName();
        final stored = await _mediaStorageService.saveCsv(
          content: csvContent,
          fileName: fileName,
        );
        return right(stored);
      } on Failure catch (failure) {
        return left(failure);
      } catch (e) {
        return left(StorageFailure('Failed to export CSV: $e'));
      }
    });
  }
}
