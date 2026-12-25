import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue.dart';

/// The only queue of writes of the app.
///
/// Who takes the action of the person calls it, and never a repository: one
/// that entered the queue from inside a queued write would wait for itself.
final Provider<WriteQueue> writeQueueProvider = Provider(
  (ref) => WriteQueue(report: ref.watch(reportErrorProvider)),
);
