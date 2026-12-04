part of 'export_bloc.dart';

/// Base class for CSV export states.
sealed class ExportState extends Equatable {
  const ExportState();

  @override
  List<Object?> get props => [];
}

/// Idle state before any export is triggered.
final class ExportIdle extends ExportState {
  /// Creates an [ExportIdle] state.
  const ExportIdle();
}

/// Export is currently generating and writing the CSV file.
final class ExportInProgress extends ExportState {
  /// Creates an [ExportInProgress] state.
  const ExportInProgress();
}

/// Export succeeded and saved the CSV to [filePath] (and optional [contentUri]).
final class ExportSuccess extends ExportState {
  /// Creates an [ExportSuccess] state.
  const ExportSuccess({required this.filePath, this.contentUri});

  /// Display path of the saved CSV file.
  final String filePath;

  /// Optional Android MediaStore content URI.
  final String? contentUri;

  @override
  List<Object?> get props => [filePath, contentUri];
}

/// Export skipped because there are no stored feedback entries.
final class ExportEmpty extends ExportState {
  /// Creates an [ExportEmpty] state.
  const ExportEmpty();
}

/// Export failed with a user-visible [message].
final class ExportFailure extends ExportState {
  /// Creates an [ExportFailure] state.
  const ExportFailure(this.message);

  /// Error description.
  final String message;

  @override
  List<Object?> get props => [message];
}
