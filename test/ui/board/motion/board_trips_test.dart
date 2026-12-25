import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/sample_task.dart';

const Duration _exit = Duration(milliseconds: 200);

void main() {
  testWidgets('a trip whose write comes together with another filter ends at '
      'once, with the selection and the focus', (tester) async {
    final container = await pumpTwoTasks(tester);
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));
    unawaited(container.toggle('t1'));

    ahead.complete();
    await tester.runAsync(
      () => container.read(writeQueueProvider).run(() async {}),
    );
    container.read(boardFilterProvider.notifier).search('regar');
    await waitForDatabase(tester);

    expect(flyingCopy('t1'), findsNothing);
    expectLanded(tester, container);
  });

  testWidgets('one that begins after another day was opened ends at once, and '
      'takes no selection', (tester) async {
    final container = await pumpTwoTasks(tester);
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));
    unawaited(container.toggle('t1'));
    container.open(saturday);
    await tester.pump();

    ahead.complete();
    await waitForDatabase(tester);

    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('so does one that begins while another week loads', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester);
    unawaited(container.toggle('t1'));
    container.open(anotherWeek);

    await waitForDatabase(tester);

    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('a trip that only takes a task to another place of its column '
      'waits for the write', (tester) async {
    final container = await pumpTwoTasks(tester);
    final trips = container.read(taskTripsProvider.notifier);
    final after = sampleTask(id: 't2').copyWith(position: -1);

    final number = trips.start(after);
    await waitForDatabase(tester);
    expect(container.read(taskTripsProvider), contains('t2'));
    expect(container.selected, isNull);

    trips.end('t2', number);
    await tester.pump();
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('a task that goes to another day leaves in its place, and gets '
      'no selection', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    final place = tester.getRect(cardPart('t1'));

    await pumpUntilDone(tester, () => container.toggle('t1'));
    await waitForDatabase(tester);

    expect(flyingCopy('t1'), findsNothing);
    expect(slotOf(tester, 't1'), place);
    await tester.pump(_exit * 0.5);
    expect(opacityOf(tester, 't1'), inExclusiveRange(0.5, 1));
    await tester.pump(wholeFlight);
    await tester.pump(wholeFlight);
    expect(cardPart('t1'), findsNothing);
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('a write that comes while the form is open flies when it '
      'closes', (tester) async {
    final container = await pumpTwoTasks(tester);
    container.read(openLayerProvider.notifier).open(const TaskFormLayer());
    await tester.pump();
    final place = tester.getRect(cardPart('t1'));

    await pumpUntilDone(tester, () => container.toggle('t1'));
    await waitForDatabase(tester);
    await tester.pump(wholeFlight);
    expect(tester.getRect(cardPart('t1')), place);
    expect(flyingCopy('t1'), findsNothing);

    container.read(openLayerProvider.notifier).close();
    await tester.pump();
    expect(copyOf(tester, 't1').topLeft, place.topLeft);
    await tester.pump(wholeFlight);
    await tester.pump();
    expectLanded(tester, container);
  });
}
