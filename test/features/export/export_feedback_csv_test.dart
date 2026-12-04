import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:user_feedback_app/core/device/device_info_service.dart';
import 'package:user_feedback_app/core/storage/media_storage_service.dart';
import 'package:user_feedback_app/features/auth/domain/entities/auth_user.dart';
import 'package:user_feedback_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:user_feedback_app/features/export/data/services/csv_export_service.dart';
import 'package:user_feedback_app/features/export/domain/usecases/export_feedback_csv.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/feedback.dart';
import 'package:user_feedback_app/features/feedback/domain/repositories/feedback_repository.dart';

class _MockFeedbackRepository extends Mock implements FeedbackRepository {}

class _MockMediaStorageService extends Mock implements MediaStorageService {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _FakeDeviceInfoService implements DeviceInfoService {
  @override
  Future<String> getDeviceSummary() async => 'Pixel 8 (Android 14, SDK 34)';
}

void main() {
  late _MockFeedbackRepository feedbackRepository;
  late _MockMediaStorageService mediaStorageService;
  late _MockAuthRepository authRepository;
  late ExportFeedbackCsv useCase;

  setUp(() {
    feedbackRepository = _MockFeedbackRepository();
    mediaStorageService = _MockMediaStorageService();
    authRepository = _MockAuthRepository();
    useCase = ExportFeedbackCsv(
      feedbackRepository: feedbackRepository,
      csvExportService: CsvExportService(_FakeDeviceInfoService()),
      mediaStorageService: mediaStorageService,
      authRepository: authRepository,
    );
  });

  test(
    'resolves two different owners per row with Users -> Auth -> uid fallback',
    () async {
      final now = DateTime.utc(2026, 12, 4, 12);
      final entries = [
        Feedback(
          id: 'fb-1',
          userId: 'u-1',
          name: 'Reporter One',
          email: 'r1@example.com',
          bugTitle: 'First Bug',
          bugDescription: 'First detailed bug description.',
          createdAt: now,
          submittedByUid: 'uid-db-owner',
        ),
        Feedback(
          id: 'fb-2',
          userId: 'u-2',
          name: 'Reporter Two',
          email: 'r2@example.com',
          bugTitle: 'Second Bug',
          bugDescription: 'Second detailed bug description.',
          createdAt: now,
          submittedByUid: 'uid-current-auth',
        ),
        Feedback(
          id: 'fb-3',
          userId: 'u-3',
          name: 'Reporter Three',
          email: 'r3@example.com',
          bugTitle: 'Third Bug',
          bugDescription: 'Third detailed bug description.',
          createdAt: now,
          submittedByUid: 'uid-raw-fallback',
        ),
      ];

      when(
        () => feedbackRepository.getAllFeedbacks(),
      ).thenAnswer((_) async => right(entries));
      when(
        () => feedbackRepository.getOwnerLabelsByUids({
          'uid-db-owner',
          'uid-current-auth',
          'uid-raw-fallback',
        }),
      ).thenAnswer(
        (_) async => right({'uid-db-owner': 'Alice Owner (alice@corp.com)'}),
      );
      when(() => authRepository.currentUser).thenReturn(
        const AuthUser(
          uid: 'uid-current-auth',
          email: 'bob@corp.com',
          displayName: 'Bob Current',
        ),
      );

      String? capturedCsv;
      when(
        () => mediaStorageService.saveCsv(
          content: any(named: 'content'),
          fileName: any(named: 'fileName'),
        ),
      ).thenAnswer((invocation) async {
        capturedCsv = invocation.namedArguments[#content] as String;
        return const StoredFileResult(
          filePath: 'Downloads/FeedbackApp/feedback_export_test.csv',
        );
      });

      final result = await useCase();

      expect(result.isRight(), isTrue);
      expect(capturedCsv, isNotNull);
      expect(capturedCsv, contains('Alice Owner (alice@corp.com)'));
      expect(capturedCsv, contains('Bob Current (bob@corp.com)'));
      expect(capturedCsv, contains('uid-raw-fallback'));
    },
  );
}
