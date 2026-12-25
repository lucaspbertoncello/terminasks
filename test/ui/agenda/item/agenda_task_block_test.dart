import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('a click on the block opens the task', (tester) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));

    await clickOn(tester, _part('title'));

    expect(calls, ['grab', 'open']);
  });

  testWidgets('a click on the box completes the task and opens nothing', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));

    await clickOn(tester, _part('box'));

    expect(calls, ['toggle']);
  });

  testWidgets('the area of the box goes 7 px beyond it', (tester) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));
    final box = tester.getRect(_part('box'));

    await tester.tapAt(box.centerLeft.translate(-6, 0));
    await tester.tapAt(box.centerRight.translate(6, 0));

    expect(calls, ['toggle', 'toggle']);
  });

  testWidgets('a click on the grip opens nothing and asks to stretch', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));

    await clickOn(tester, _part('grip'));

    expect(calls, ['stretch']);
  });

  testWidgets('only the main button takes the block', (tester) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));

    await clickOn(tester, _part('title'), buttons: kSecondaryButton);

    expect(calls, isEmpty);
  });

  testWidgets('a finger takes it too, and the event says it is one', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));

    final finger = await tester.startGesture(tester.getCenter(_part('title')));
    await finger.cancel();

    expect(calls, ['grab']);
  });

  testWidgets('the grip is over the box of a short block', (tester) async {
    final calls = <String>[];
    await pumpAgendaItem(
      tester,
      sampleBlock(calls: calls),
      size: const Size(300, 19),
    );
    final box = tester.getRect(_part('box'));

    await tester.tapAt(box.bottomCenter.translate(0, -1));

    expect(calls, ['stretch']);
  });

  testWidgets('a done task is not moved, and has no grip', (tester) async {
    final calls = <String>[];
    final done = bread().copyWith(status: TaskStatus.done);
    await pumpAgendaItem(tester, sampleBlock(task: done, calls: calls));

    expect(_part('grip'), findsNothing);
    await clickOn(tester, _part('title'));

    expect(calls, ['open']);
  });

  testWidgets('the mouse turns into the hand that holds, and into the arrows '
      'on the grip', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_part('title')));
    expect(cursorOfMouse(), SystemMouseCursors.grab);
    await mouse.moveTo(tester.getCenter(_part('grip')));
    expect(cursorOfMouse(), SystemMouseCursors.resizeUpDown);
    await mouse.moveTo(tester.getCenter(_part('box')));
    expect(cursorOfMouse(), SystemMouseCursors.click);
  });

  testWidgets('a block that moves has the hand closed', (tester) async {
    await pumpAgendaItem(tester, sampleBlock(isMoving: true));
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_part('title')));

    expect(cursorOfMouse(), SystemMouseCursors.grabbing);
  });

  testWidgets('the fuse leaves the mouse to the grip under it', (tester) async {
    final calls = <String>[];
    final burning = bread().copyWith(
      priority: TaskPriority.extreme,
      endTime: ClockTime(16, 0),
    );
    await pumpAgendaItem(tester, sampleBlock(task: burning, calls: calls));
    final fuse = tester.getRect(_part('fuse'));
    final mouse = await addMouse(tester);

    await mouse.moveTo(fuse.center);
    expect(cursorOfMouse(), SystemMouseCursors.resizeUpDown);
    await tester.tapAt(fuse.center);

    expect(calls, ['stretch']);
  });

  testWidgets('the line across a done title is fg3 at 55%', (tester) async {
    final colors = clayPalette(Tone.dark);
    final struck = TerminalTints(colors, Tone.dark).agenda.struckLine;
    final done = bread().copyWith(status: TaskStatus.done);

    for (final item in [sampleBlock(task: done), sampleChip(task: done)]) {
      await pumpAgendaItem(tester, item);

      final style = tester.widget<TitleText>(find.byType(TitleText)).style;
      expect(style.decoration, TextDecoration.lineThrough);
      expect(style.decorationColor, struck);
    }
  });
}
