import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../input/has_focus.dart';
import '../pump/pump_cards.dart';
import '../pump/pump_day.dart';
import '../pump/pump_until_done.dart';
import '../sound/play_nothing.dart';
import '../tasks/sample_task.dart';
import 'flying_cards.dart';
import 'moving_card.dart';

/// The day of the clock of the tests.
final Day today = Day(2026, 12, 24);

/// Another day of the same week.
final Day saturday = Day(2026, 12, 26);

/// A day of the next week, which is still to be read.
final Day anotherWeek = Day(2026, 12, 30);

/// What the tests of the trips ask of the app.
extension TripScene on ProviderContainer {
  /// The id of the selected task.
  String? get selected => read(selectedTaskProvider);

  /// Completes the task [id], or reopens it.
  Future<Object?> toggle(String id) => read(taskActionsProvider).toggle(id);

  /// Opens [day].
  void open(Day day) => read(openDayProvider.notifier).open(day);
}

/// Shows the whole app with `t1` and `t2`, to do on [day], which is the open
/// one: [today] when it is not given. The sounds go to [playSound].
Future<ProviderContainer> pumpTwoTasks(
  WidgetTester tester, {
  Day? day,
  SoundPlayer playSound = playNothing,
}) async {
  final on = day ?? today;
  final container = await pumpDay(
    tester,
    tasks: [
      for (final (index, id) in ['t1', 't2'].indexed)
        sampleTask(id: id)
            .copyWith(day: on, dueDay: on, position: index.toDouble()),
    ],
    playSound: playSound,
  );
  container.open(on);
  await waitForDatabase(tester);
  await tester.pump(wholeFlight);
  return container;
}

/// Completes `t1`, whose copy is then in the air.
Future<void> takeOff(WidgetTester tester, ProviderContainer container) async {
  await pumpUntilDone(tester, () => container.toggle('t1'));
  await waitForDatabase(tester);
  await tester.pump(const Duration(milliseconds: 100));
  expect(flyingCopy('t1'), findsOneWidget);
  expect(container.read(taskTripsProvider), contains('t1'));
}

/// How long a card flies to another day.
const Duration dayFlight = Duration(milliseconds: 660);

/// Completes `t1`, which goes from the open day to [today]: its copy is then in
/// the air, in the first instant of its flight.
Future<void> depart(WidgetTester tester, ProviderContainer container) async {
  await pumpUntilDone(tester, () => container.toggle('t1'));
  await waitForDatabase(tester);
}

/// Expects `t1` to be in its place, selected and with the focus, and nothing on
/// its way.
void expectLanded(WidgetTester tester, ProviderContainer container) {
  expect(tester.getRect(cardPart('t1')), slotOf(tester, 't1'));
  expect(container.selected, 't1');
  expect(hasFocus(tester, cardPart('t1')), isTrue);
  expectAllLanded(tester, container);
}
