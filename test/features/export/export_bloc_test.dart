import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:user_feedback_app/core/errors/failures.dart';
import 'package:user_feedback_app/core/storage/media_storage_service.dart';
import 'package:user_feedback_app/features/export/domain/usecases/export_feedback_csv.dart';
import 'package:user_feedback_app/features/export/presentation/bloc/export_bloc.dart';

class _MockExportFeedbackCsv extends Mock implements ExportFeedbackCsv {}

void main() {
  late _MockExportFeedbackCsv exportFeedbackCsv;

  setUp(() {
    exportFeedbackCsv = _MockExportFeedbackCsv();
  });

  ExportBloc buildBloc() => ExportBloc(exportFeedbackCsv: exportFeedbackCsv);

  group('ExportBloc', () {
    blocTest<ExportBloc, ExportState>(
      'emits [ExportInProgress, ExportEmpty] when there is no data to export',
      setUp: () =>
          when(() => exportFeedbackCsv()).thenAnswer((_) async => right(null)),
      build: buildBloc,
      act: (bloc) => bloc.add(const ExportRequested()),
      expect: () => [const ExportInProgress(), const ExportEmpty()],
    );

    blocTest<ExportBloc, ExportState>(
      'emits [ExportInProgress, ExportSuccess] when CSV is saved',
      setUp: () => when(() => exportFeedbackCsv()).thenAnswer(
        (_) async => right(
          const StoredFileResult(
            filePath: 'Downloads/FeedbackApp/feedback_export_20261204.csv',
            contentUri: 'content://media/downloads/99',
          ),
        ),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const ExportRequested()),
      expect: () => [
        const ExportInProgress(),
        const ExportSuccess(
          filePath: 'Downloads/FeedbackApp/feedback_export_20261204.csv',
          contentUri: 'content://media/downloads/99',
        ),
      ],
    );

    blocTest<ExportBloc, ExportState>(
      'emits [ExportInProgress, ExportFailure] when export fails',
      setUp: () => when(() => exportFeedbackCsv()).thenAnswer(
        (_) async => left(const StorageFailure('Permission denied')),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const ExportRequested()),
      expect: () => [
        const ExportInProgress(),
        const ExportFailure('Permission denied'),
      ],
    );
  });
}
