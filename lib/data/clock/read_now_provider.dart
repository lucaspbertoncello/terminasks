import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The clock of the app: each call gives the current moment, in local time.
///
/// Nothing else reads the clock of the computer, so a test can choose the time.
final Provider<DateTime Function()> readNowProvider = Provider(
  (ref) => DateTime.now,
);
