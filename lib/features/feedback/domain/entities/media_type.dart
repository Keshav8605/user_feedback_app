/// Supported media attachment types for a feedback entry.
enum MediaType {
  /// Still image or screenshot.
  image,

  /// Recorded or picked video clip.
  video;

  /// Parses a stored string value into a [MediaType], defaulting to [image].
  static MediaType fromString(String value) {
    return switch (value.toLowerCase()) {
      'video' => MediaType.video,
      _ => MediaType.image,
    };
  }
}
