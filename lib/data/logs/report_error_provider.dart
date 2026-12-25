import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tells of an error that nobody expected. It never throws.
typedef ReportError = void Function(Object error, StackTrace? stack);

/// Where the errors that nobody expected are told.
///
/// It does nothing until the startup gives the one that writes them to a file.
final Provider<ReportError> reportErrorProvider = Provider((ref) => (_, _) {});
