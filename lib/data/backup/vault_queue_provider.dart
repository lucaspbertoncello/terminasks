import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue.dart';

/// What changes the vault, one thing after the other: a key that got there late
/// would bring back the one that was forgotten.
///
/// Not the queue of the database: the vault may wait minutes for the password
/// of the person, and neither a task nor closing the app waits for that.
final Provider<WriteQueue> vaultQueueProvider = Provider(
  (ref) => WriteQueue(report: ref.watch(reportErrorProvider)),
);
