import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The clock of the app: each call gives the current moment, in local time.
///
/// The startup overrides it with the clock it loaded the data with, so a test
/// can choose the time.
final Provider<DateTime Function()> readNowProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the clock.'),
);
