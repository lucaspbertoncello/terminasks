import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';

import '../clock/moved_clock.dart';
import '../fakes/watched_tasks_repository.dart';
import '../tasks/agenda_tasks.dart';
import 'last_minute.dart';

/// Shows [view] at the last minute of [day], with `noon` from 12:00 to 14:00 of
/// it, and `next` at the same hours of the day after.
Future<(ProviderContainer, MovedClock)> pumpEndOf(
  WidgetTester tester,
  Day day, {
  AppView view = AppView.agenda,
}) {
  return pumpLastMinute(
    tester,
    view: view,
    start: DateTime(day.year, day.month, day.dayOfMonth, 23, 59),
    tasks: [
      timedTask('noon', start: 12, end: 14, day: day),
      timedTask('next', start: 12, end: 14, day: day.addDays(1)),
    ],
    overrides: [watchedTasksRepository()],
  );
}

/// What the turn of the day of [pumpEndOf] says.
const String oneTurnedText = 'virou o dia: 1 tarefa foi para atrasado';

/// Takes the clock to the midnight after [day], and lets the app read it.
Future<void> passMidnight(WidgetTester tester, MovedClock clock, Day day) {
  final next = day.addDays(1);
  return clock.pass(tester, DateTime(next.year, next.month, next.dayOfMonth));
}

/// Keeps the database from saving until what this gives is completed.
Completer<void> holdWrites(ProviderContainer container) {
  final gate = Completer<void>();
  unawaited(container.read(writeQueueProvider).run(() => gate.future));
  return gate;
}
