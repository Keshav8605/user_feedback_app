import 'package:logger/logger.dart';

/// Shared application logger configured for clean structured output.
final Logger appLogger = Logger(
  printer: PrettyPrinter(methodCount: 1, errorMethodCount: 5, lineLength: 90),
);
