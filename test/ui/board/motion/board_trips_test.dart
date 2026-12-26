import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/sample_task.dart';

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
    final before = sampleTask(id: 't2');

    final number = trips.start(
      before: before,
      after: before.copyWith(position: -1),
    );
    await waitForDatabase(tester);
    expect(container.read(taskTripsProvider), contains('t2'));
    expect(container.selected, isNull);

    trips.end('t2', number);
    await tester.pump();
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('it waits too while the card only shows what was saved before '
      'the trip', (tester) async {
    final container = await pumpTwoTasks(tester);
    final trips = container.read(taskTripsProvider.notifier);
    final retitled = sampleTask().copyWith(title: 'Podar as plantas');

    final number = trips.start(
      before: retitled,
      after: retitled.copyWith(status: TaskStatus.done),
    );
    await changeBoard(tester, container, (tasks) => tasks.save(retitled));

    expect(container.read(taskTripsProvider), contains('t1'));
    expect(container.selected, isNull);
    trips.end('t1', number);
    await tester.pump();
    expectAllLanded(tester, container);
  });

  testWidgets('and while it shows what an earlier trip of the task saved', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester);
    final trips = container.read(taskTripsProvider.notifier);
    final (first, second, third) = (
      sampleTask().copyWith(position: -1),
      sampleTask().copyWith(position: -2),
      sampleTask().copyWith(position: -3),
    );
    trips
      ..start(before: sampleTask(), after: first)
      ..start(before: first, after: second);
    final number = trips.start(before: second, after: third);

    await changeBoard(tester, container, (tasks) => tasks.save(first));

    expect(container.read(taskTripsProvider), contains('t1'));
    trips.end('t1', number);
    await tester.pump();
    expectAllLanded(tester, container);
  });

  testWidgets('a trip saved under the form ends where a later edit took the '
      'card', (tester) async {
    final container = await pumpTwoTasks(tester);
    container
        .read(openLayerProvider.notifier)
        .open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump();

    await pumpUntilDone(tester, () => container.toggle('t1'));
    await changeBoard(tester, container, (tasks) async {
      final task = await tasks.find('t1');
      await tasks.save(
        task!.copyWith(status: TaskStatus.doing, doneOnDay: () => null),
      );
    });
    container.read(openLayerProvider.notifier).close();
    await tester.pump();
    await tester.pump(wholeFlight);
    await tester.pump();

    expect(
      find.descendant(of: columnOf(TaskStatus.doing), matching: cardPart('t1')),
      findsOneWidget,
    );
    expectLanded(tester, container);
  });

  testWidgets('a task that goes to another day keeps its place until its copy '
      'gets there, and gets no selection', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    final place = tester.getRect(cardPart('t1'));

    await pumpUntilDone(tester, () => container.toggle('t1'));
    await waitForDatabase(tester);

    expect(copyOf(tester, 't1'), place);
    expect(slotOf(tester, 't1'), place);
    await tester.pump(wholeFlight);
    await tester.pump(wholeFlight);
    expect(cardPart('t1'), findsNothing);
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('a write that comes while the form is open flies when it '
      'closes', (tester) async {
    final container = await pumpTwoTasks(tester);
    container
        .read(openLayerProvider.notifier)
        .open(const TaskFormLayer(NewTaskTarget()));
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
