import 'package:csv/csv.dart';
import 'package:intl/intl.dart';

import '../../../../core/device/device_info_service.dart';
import '../../../feedback/domain/entities/feedback.dart';

/// Generates RFC 4180-compliant, Excel-compatible (UTF-8 BOM) CSV exports.
class CsvExportService {
  /// Creates a [CsvExportService] using [_deviceInfoService].
  const CsvExportService(this._deviceInfoService);

  final DeviceInfoService _deviceInfoService;

  static const List<String> _headers = [
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
  ];

  /// Builds a timestamped filename (`feedback_export_YYYYMMDD_HHmmss.csv`).
  String buildFileName([DateTime? timestamp]) {
    final stamp = DateFormat(
      'yyyyMMdd_HHmmss',
    ).format(timestamp ?? DateTime.now());
    return 'feedback_export_$stamp.csv';
  }

  /// Converts [feedbacks] into a UTF-8 BOM CSV string matching the spec columns.
  Future<String> generateCsv(
    List<Feedback> feedbacks, {
    Map<String, String> ownerLabelsByUid = const {},
    String? fallbackOwnerUid,
    String? fallbackOwnerLabel,
  }) async {
    final deviceSummary = await _deviceInfoService.getDeviceSummary();

    final rows = <List<dynamic>>[
      _headers,
      ...feedbacks.map((item) {
        final owner = _resolveOwner(
          item.submittedByUid,
          ownerLabelsByUid: ownerLabelsByUid,
          fallbackOwnerUid: fallbackOwnerUid,
          fallbackOwnerLabel: fallbackOwnerLabel,
        );

        final phonePart = (item.phone != null && item.phone!.trim().isNotEmpty)
            ? ' | Phone: ${item.phone!.trim()}'
            : '';
        final userDetails =
            'Name: ${item.name} | Email: ${item.email}$phonePart';

        final mediaLinks = item.media
            .map((m) {
              final rel = m.relativePath?.trim();
              if (rel != null && rel.isNotEmpty) return rel;
              final path = m.filePath.trim();
              if (path.isNotEmpty) return path;
              return m.contentUri ?? '';
            })
            .where((entry) => entry.isNotEmpty)
            .join('; ');
        final descriptionAndMedia = mediaLinks.isEmpty
            ? '${item.bugDescription}\nSubmitted: ${item.createdAt.toIso8601String()}'
            : '${item.bugDescription}\nMedia: $mediaLinks\nSubmitted: ${item.createdAt.toIso8601String()}';

        return [
          owner,
          userDetails,
          item.bugTitle,
          deviceSummary,
          descriptionAndMedia,
        ];
      }),
    ];

    final codec = Csv(addBom: true);
    return codec.encode(rows);
  }

  String _resolveOwner(
    String submittedByUid, {
    required Map<String, String> ownerLabelsByUid,
    String? fallbackOwnerUid,
    String? fallbackOwnerLabel,
  }) {
    final stored = ownerLabelsByUid[submittedByUid];
    if (stored != null && stored.trim().isNotEmpty) {
      return stored.trim();
    }
    if (fallbackOwnerLabel != null &&
        fallbackOwnerLabel.trim().isNotEmpty &&
        (fallbackOwnerUid == null || fallbackOwnerUid == submittedByUid)) {
      return fallbackOwnerLabel.trim();
    }
    return submittedByUid;
  }
}
