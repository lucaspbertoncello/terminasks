import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// Runs [write] in the queue of writes, and gives why nothing was saved, or null
/// when it was.
Future<WriteFailure?> writeInQueue(
  Ref ref,
  Future<void> Function() write,
) async {
  try {
    await ref.read(writeQueueProvider).run(write);
    return null;
  } on WriteFailure catch (failure) {
    return failure;
  } on Exception catch (error) {
    // A reading that failed before the write.
    return WriteFailure(isDiskFull: false, cause: error);
  }
}
