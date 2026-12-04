import 'package:flutter_test/flutter_test.dart';
import 'package:user_feedback_app/core/device/device_info_service.dart';
import 'package:user_feedback_app/features/export/data/services/csv_export_service.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/feedback.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/feedback_media.dart';
import 'package:user_feedback_app/features/feedback/domain/entities/media_type.dart';

class _FakeDeviceInfoService implements DeviceInfoService {
  const _FakeDeviceInfoService(this.summary);

  final String summary;

  @override
  Future<String> getDeviceSummary() async => summary;
}

void main() {
  const deviceSummary = 'Google Pixel 8 (Android 14, SDK 34)';
  const service = CsvExportService(_FakeDeviceInfoService(deviceSummary));

  group('CsvExportService', () {
    test(
      'buildFileName formats timestamp as feedback_export_YYYYMMDD_HHmmss.csv',
      () {
        final stamp = DateTime(2026, 12, 4, 9, 5, 3);
        expect(
          service.buildFileName(stamp),
          'feedback_export_20261204_090503.csv',
        );
      },
    );

    test('generateCsv includes UTF-8 BOM and exact 5 spec headers', () async {
      final result = await service.generateCsv(const []);
      expect(result.startsWith('\uFEFF'), isTrue);
      expect(
        result,
        contains(
          'Device Owner,User Details,Bug/Issue,User Device,Description and Media Links',
        ),
      );
    });

    test(
      'generateCsv formats all 5 columns with DeviceInfoService and owner',
      () async {
        final createdAt = DateTime.utc(2026, 12, 4, 10, 30);
        final feedback = Feedback(
          id: 'fb-1',
          userId: 'u-1',
          name: 'Alice, Jr.',
          email: 'alice@example.com',
          phone: '+1 555 0100',
          bugTitle: 'Crash on "Pay Now"',
          bugDescription:
              'Line 1: Tap button\nLine 2: App closes, unexpectedly',
          createdAt: createdAt,
          submittedByUid: 'uid-owner-1',
          media: [
            FeedbackMedia(
              id: 'm-1',
              feedbackId: 'fb-1',
              filePath: 'Download/FeedbackApp/media/a (1).png',
              relativePath: 'Download/FeedbackApp/media/a (1).png',
              contentUri: 'content://media/external_primary/downloads/35',
              fileName: 'a (1).png',
              mimeType: 'image/png',
              mediaType: MediaType.image,
              sizeBytes: 100,
              createdAt: createdAt,
            ),
            FeedbackMedia(
              id: 'm-2',
              feedbackId: 'fb-1',
              filePath: 'Download/FeedbackApp/media/b.mp4',
              fileName: 'b.mp4',
              mimeType: 'video/mp4',
              mediaType: MediaType.video,
              sizeBytes: 200,
              createdAt: createdAt,
            ),
            FeedbackMedia(
              id: 'm-3',
              feedbackId: 'fb-1',
              filePath: '',
              contentUri: 'content://media/external_primary/downloads/99',
              fileName: 'c.png',
              mimeType: 'image/png',
              mediaType: MediaType.image,
              sizeBytes: 50,
              createdAt: createdAt,
            ),
          ],
        );

        final result = await service.generateCsv(
          [feedback],
          ownerLabelsByUid: const {
            'uid-owner-1': 'Device Owner (owner@example.com)',
          },
        );

        expect(result, contains('Device Owner (owner@example.com)'));
        expect(
          result,
          contains(
            '"Name: Alice, Jr. | Email: alice@example.com | Phone: +1 555 0100"',
          ),
        );
        expect(result, contains('"Crash on ""Pay Now"""'));
        expect(result, contains('"$deviceSummary"'));
        expect(
          result,
          contains(
            '"Line 1: Tap button\nLine 2: App closes, unexpectedly\nMedia: Download/FeedbackApp/media/a (1).png; Download/FeedbackApp/media/b.mp4; content://media/external_primary/downloads/99\nSubmitted: 2026-12-04T10:30:00.000Z"',
          ),
        );
      },
    );
  });
}
