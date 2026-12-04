import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/usecases/export_feedback_csv.dart';

part 'export_event.dart';
part 'export_state.dart';

/// Manages CSV export of all locally stored feedback entries.
class ExportBloc extends Bloc<ExportEvent, ExportState> {
  /// Creates an [ExportBloc].
  ExportBloc({required ExportFeedbackCsv exportFeedbackCsv})
    : _exportFeedbackCsv = exportFeedbackCsv,
      super(const ExportIdle()) {
    on<ExportRequested>(_onExportRequested);
  }

  final ExportFeedbackCsv _exportFeedbackCsv;

  Future<void> _onExportRequested(
    ExportRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state is ExportInProgress) return;
    emit(const ExportInProgress());

    final result = await _exportFeedbackCsv();
    result.fold((failure) => emit(ExportFailure(failure.message)), (stored) {
      if (stored == null) {
        emit(const ExportEmpty());
      } else {
        emit(
          ExportSuccess(
            filePath: stored.filePath,
            contentUri: stored.contentUri,
          ),
        );
      }
    });
  }
}
