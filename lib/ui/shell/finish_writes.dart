import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';

const Duration _longestWait = Duration(seconds: 2);

/// Waits until what was asked to be saved in the app of [container] is saved,
/// and what was written in the notes too, 2 s at most.
///
/// What the app never used is not started for it.
Future<void> finishWrites(ProviderContainer container) async {
  if (container.read(noteWritesProvider.exists)) {
    // It enters the queue before the queue is asked when it ends.
    unawaited(container.read(noteWritesProvider.notifier).flush());
  }
  if (container.read(writeQueueProvider.exists)) {
    final writes = container.read(writeQueueProvider);
    await writes.settled.timeout(_longestWait, onTimeout: () {});
  }
}
