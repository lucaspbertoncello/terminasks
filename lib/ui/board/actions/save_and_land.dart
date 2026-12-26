import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

/// Saves a task by [save], in the queue of writes, and has [land] tell what came
/// of it, given what [save] gives and the day that was open when the person
/// acted.
///
/// Gives why it was not saved, or null when it was or when there was none.
Future<WriteFailure?> saveAndLand<T extends Object>(
  Ref ref,
  Future<T?> Function() save,
  void Function(T saved, Day openDay) land,
) async {
  // Another day may open before the write ends.
  final openDay = ref.read(openDayProvider);
  T? saved;
  final failure = await writeInQueue(ref, () async => saved = await save());
  final outcome = saved;
  if (outcome != null && ref.mounted) {
    land(outcome, openDay);
  }
  return failure;
}
