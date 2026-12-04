import 'package:equatable/equatable.dart';

import 'media_type.dart';

/// Represents a media attachment (screenshot, image, or video) for a feedback.
class FeedbackMedia extends Equatable {
  /// Creates a [FeedbackMedia] attachment.
  const FeedbackMedia({
    required this.id,
    required this.feedbackId,
    required this.filePath,
    required this.fileName,
    required this.mimeType,
    required this.mediaType,
    required this.sizeBytes,
    required this.createdAt,
    this.relativePath,
    this.contentUri,
  });

  /// Unique attachment identifier.
  final String id;

  /// Parent feedback identifier.
  final String feedbackId;

  /// Local file system path.
  final String filePath;

  /// Human-readable relative path (e.g. `Download/FeedbackApp/media/<name>`).
  final String? relativePath;

  /// Optional Android MediaStore content URI.
  final String? contentUri;

  /// Display file name.
  final String fileName;

  /// MIME type string.
  final String mimeType;

  /// Media kind ([MediaType.image] or [MediaType.video]).
  final MediaType mediaType;

  /// File size in bytes.
  final int sizeBytes;

  /// Attachment creation timestamp.
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    feedbackId,
    filePath,
    relativePath,
    contentUri,
    fileName,
    mimeType,
    mediaType,
    sizeBytes,
    createdAt,
  ];
}
