import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../support/drag/block_in_hand.dart';
import '../support/input/has_focus.dart';
import '../support/input/scroll_with_two_fingers.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/sound/recorded_sounds.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _tuesday = Day(2026, 12, 22);

void main() {
  testWidgets('more than 5 px from the press the block is dragged, and nothing '
      'of a click is left', (tester) async {
    final sounds = RecordedSounds();
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      playSound: sounds.play,
    );
    final title = tester.getCenter(agendaBlock('noon', 'title'));
    final hand = await BlockInHand.press(tester, title);
    await hand.bringBy(const Offset(3, 4));
    expect(agendaDragOf(tester), isNull);

    await hand.bringBy(const Offset(3, 4.2));
    expect(agendaTargetOf(tester), '2026-12-24 12:00-14:00');
    await hand.bringBy(const Offset(0, 1));
    await hand.drop();
    await settleLayer(tester);

    expect(agendaDragOf(tester), isNull);
    expect(container.read(openLayerProvider), isNull);
    expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
  }, variant: onWindows);

  testWidgets('up to 5 px it is a click, which opens the form', (tester) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    final title = tester.getCenter(agendaBlock('noon', 'title'));
    final hand = await BlockInHand.press(tester, title);

    await hand.bringBy(const Offset(3, 4));
    await hand.release();
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    expect(agendaDragOf(tester), isNull);
    // Behind the form nothing is dragged, and it is once the form is closed.
    final behind = await BlockInHand.take(tester, 'noon', press: title);
    expect(agendaDragOf(tester), isNull);
    await behind.loseMouse();
    layersOf(tester).close();
    await settleLayer(tester);
    final again = await BlockInHand.take(tester, 'noon');
    expect(agendaDragOf(tester), isNotNull);
    await again.loseMouse();
  }, variant: onWindows);

  for (final (name, layer) in const [
    ('a form', TaskFormLayer(NewTaskTarget())),
    ('the help', HelpLayer()),
  ]) {
    testWidgets('$name that opens before the mouse moves keeps the block in '
        'its place', (tester) async {
      final noon = timedTask('noon', start: 12, end: 14);
      final container = await pumpAgendaDay(tester, tasks: [noon]);
      final title = tester.getCenter(agendaBlock('noon', 'title'));
      final hand = await BlockInHand.press(tester, title);
      layersOf(tester).open(layer);

      await hand.bringBy(const Offset(0, 60));
      expect(agendaDragOf(tester), isNull);
      await hand.drop();

      final tasks = container.read(tasksRepositoryProvider);
      expect(await tester.runAsync(() => tasks.find('noon')), noon);
    }, variant: onWindows);
  }

  testWidgets('a pen drags as the mouse does, and has the task selected and '
      'with the focus', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
    );

    final hand = await BlockInHand.take(
      tester,
      'noon',
      kind: PointerDeviceKind.stylus,
    );
    await tester.pump();

    expect(agendaDragOf(tester)?.task.id, 'noon');
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
    await hand.drop();
  }, variant: onWindows);

  testWidgets('a finger and two fingers over a block scroll the agenda', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      physicalSize: const Size(980, 640),
    );
    final block = tester.getCenter(agendaBlock('noon'));
    final before = agendaScroll(tester).pixels;

    await scrollWithTwoFingers(tester, block, pan: const Offset(0, -60));
    await tester.pumpAndSettle();
    final after = agendaScroll(tester).pixels;
    expect(after, greaterThan(before));

    final finger = await tester.startGesture(block);
    await finger.moveBy(const Offset(0, 40));
    await tester.pump();
    await finger.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(agendaDragOf(tester), isNull);
    expect(agendaScroll(tester).pixels, lessThan(after));
    await finger.up();
    await tester.pumpAndSettle();

    final hand = await BlockInHand.take(tester, 'noon');
    expect(agendaDragOf(tester), isNotNull);
    await hand.loseMouse();
  }, variant: onWindows);

  for (final (name, item) in [
    ('a done block', agendaBlock('done', 'title')),
    ('a plate', agendaBlock('past')),
    ('a chip', agendaChip('any', 'title')),
    ('the box of a block', agendaBlock('noon', 'box')),
  ]) {
    testWidgets('$name is not dragged', (tester) async {
      await pumpAgendaDay(
        tester,
        tasks: [
          timedTask('noon', start: 12, end: 14),
          timedTask(
            'done',
            start: 8,
            end: 10,
          ).copyWith(status: TaskStatus.done),
          timedTask(
            'past',
            start: 9,
            end: 11,
            day: _tuesday,
          ).copyWith(status: TaskStatus.done),
          anyTimeTask('any'),
        ],
      );
      final hand = await BlockInHand.press(tester, tester.getCenter(item));

      await hand.bringBy(const Offset(0, 60));

      expect(agendaDragOf(tester), isNull);
      await hand.loseMouse();
      // Of the same agenda, one that can be.
      final other = await BlockInHand.take(tester, 'noon');
      expect(agendaDragOf(tester), isNotNull);
      await other.loseMouse();
    }, variant: onWindows);
  }

  testWidgets('the right button does not drag', (tester) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    final mouse = await tester.startGesture(
      tester.getCenter(agendaBlock('noon', 'title')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await mouse.moveBy(const Offset(0, 60));
    await tester.pump();

    expect(agendaDragOf(tester), isNull);
    await mouse.up();
    final hand = await BlockInHand.take(tester, 'noon');
    expect(agendaDragOf(tester), isNotNull);
    await hand.loseMouse();
  }, variant: onWindows);
}
