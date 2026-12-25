import 'package:flutter/animation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../pump/pump_cards.dart';
import '../pump/pump_day.dart';
import '../tasks/tasks_in_a_row.dart';
import 'moving_card.dart';
import 'trip_scene.dart';

/// The day after [today].
final Day friday = today.addDays(1);

/// How long the cards of a day take to go away.
const Duration dayOut = Duration(milliseconds: 140);

/// How long after them the ones of the new day begin to come in.
const Duration dayInDelay = Duration(milliseconds: 130);

/// How long each card takes to come in.
const Duration dayIn = Duration(milliseconds: 380);

/// The curve of the cards that go away.
const Curve leave = Cubic(0.4, 0, 1, 1);

/// The curve of the cards that come in.
const Curve glide = Cubic(0.16, 1, 0.3, 1);

/// The tasks of [tasksInARow], called [name] and a number, on [day].
List<Task> tasksOn(Day day, TaskStatus status, int count, String name) {
  return [
    for (final task in tasksInARow(status, count, name: name))
      task.copyWith(day: day, dueDay: day),
  ];
}

/// Shows the whole app on [today], which has `old0` and `old1` under way, with
/// `new0` and `new1` to do and `done0` done on [friday].
Future<ProviderContainer> pumpTwoDays(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) {
  return pumpDay(tester, tasks: twoDays, overrides: overrides);
}

/// The tasks of [pumpTwoDays].
final List<Task> twoDays = [
  ...tasksOn(today, TaskStatus.doing, 2, 'old'),
  ...tasksOn(friday, TaskStatus.todo, 2, 'new'),
  ...tasksOn(friday, TaskStatus.done, 1, 'done'),
];

/// How far to the right of its place the card of the task [id] is seen.
double asideOf(WidgetTester tester, String id) {
  return tester.getRect(cardPart(id)).left - slotOf(tester, id).left;
}

/// Expects the card of the task [id] to be seen [aside] of its place, with
/// [opacity].
void expectSeen(
  WidgetTester tester,
  String id, {
  required double aside,
  required double opacity,
}) {
  expect(asideOf(tester, id), closeTo(aside, 0.05), reason: id);
  expect(opacityOf(tester, id), closeTo(opacity, 0.002), reason: id);
}

/// Expects the card of the task [id] to be whole and in its place.
void expectAtRest(WidgetTester tester, String id) {
  expectSeen(tester, id, aside: 0, opacity: 1);
}

/// Expects the cards of the tasks [ids] to be whole and in their places.
void expectAllAtRest(WidgetTester tester, Iterable<String> ids) {
  for (final id in ids) {
    expectAtRest(tester, id);
  }
}
