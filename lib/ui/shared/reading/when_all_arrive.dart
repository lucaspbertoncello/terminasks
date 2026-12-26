import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What [build] gives once all the [readings] came.
///
/// A failure is worth more than what was read before it: the first one, in the
/// order of the list, is what it gives. Otherwise it is loading while one of
/// them is not here, also one that is read again and still has its old value.
AsyncValue<T> whenAllArrive<T>(
  List<AsyncValue<Object?>> readings,
  T Function() build,
) {
  for (final reading in readings) {
    if (reading case AsyncError(:final error, :final stackTrace)) {
      return AsyncError(error, stackTrace);
    }
  }
  return readings.every((reading) => reading is AsyncData)
      ? AsyncData(build())
      : const AsyncLoading();
}
