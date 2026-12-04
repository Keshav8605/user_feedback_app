part of 'export_bloc.dart';

/// Base class for CSV export events.
sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the user requests exporting all feedback to CSV.
final class ExportRequested extends ExportEvent {
  /// Creates an [ExportRequested] event.
  const ExportRequested();
}
