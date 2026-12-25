import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/oracle/measured_moment.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/color_slack.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

const Size _size = Size(300, 28);

Finder _part(String key) => find.byKey(ValueKey(key));

Rect _inChip(WidgetTester tester, String part) {
  return tester.getRect(_part(part)).shift(-itemCorner);
}

void main() {
  final colors = clayPalette(Tone.dark);
  final agenda = TerminalTints(colors, Tone.dark).agenda;

  testWidgets('the title opens the task, and the box completes it', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleChip(calls: calls), size: _size);

    await clickOn(tester, _part('title'));
    await clickOn(tester, _part('box'));

    expect(calls, ['open', 'toggle']);
  });

  testWidgets('a click on the rest of the chip does nothing', (tester) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleChip(calls: calls), size: _size);

    await tester.tapAt(itemCorner.translate(1, 14));
    await tester.tapAt(itemCorner.translate(297, 14));

    expect(calls, isEmpty);
  });

  testWidgets('the box, the tag and the title are in one line', (tester) async {
    final urgent = bread().copyWith(priority: TaskPriority.extreme);
    await pumpAgendaItem(tester, sampleChip(task: urgent), size: _size);

    expect(_inChip(tester, 'box'), const Rect.fromLTWH(9, 8, 13, 13));
    final tag = _inChip(tester, 'extreme');
    expect((tag.left, tag.top, tag.height), (30, 5, 18));
    final title = _inChip(tester, 'title');
    expect((title.left, title.top, title.height), (tag.right + 8, 1, 26));
    expect(title.right, 291);
  });

  testWidgets('a narrow chip keeps the tag whole and paints nothing outside', (
    tester,
  ) async {
    final urgent = bread().copyWith(priority: TaskPriority.extreme);
    await pumpAgendaItem(
      tester,
      sampleChip(task: urgent),
      size: const Size(59, 28),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('!extreme'), findsOneWidget);
    final photo = await capturePixels(tester);
    expect([
      for (var x = 99; x < 200; x++) photo.at(x, 54),
    ], everyElement(colors.bg));
  });

  testWidgets('a late chip is red', (tester) async {
    await pumpAgendaItem(
      tester,
      sampleChip(category: house, isLate: true),
      size: _size,
    );

    final photo = await capturePixels(tester);

    expect(
      photo.at(43, 54),
      isSameColorAs(
        agenda.ground(colors.red, isHovered: false, isDone: false),
        threshold: colorSlack,
      ),
    );
  });

  testWidgets('the screen reader hears the card of the task and the box', (
    tester,
  ) async {
    final done = bread().copyWith(status: TaskStatus.done);
    await pumpAgendaItem(tester, sampleChip(task: done), size: _size);
    final label = taskLabel(done, now: measuredMoment, category: null);

    expect(find.semantics.byLabel(label), findsOne);
    expect(find.semantics.byLabel('Reabrir: Comprar pão'), findsOne);
  });

  testWidgets('the node that is given goes to the title, which Enter opens', (
    tester,
  ) async {
    final calls = <String>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(
      tester,
      sampleChip(focusNode: focus, calls: calls),
      size: _size,
    );

    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(focus.hasPrimaryFocus, isTrue);
    expect(calls, ['open']);
  });

  testWidgets('the ring is around the chip while the keyboard is inside it', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleChip(), size: _size);
    Future<Color> ring() async {
      await tester.pumpAndSettle();
      return (await capturePixels(tester)).at(39, 54);
    }

    expect(await ring(), colors.bg);
    await pressTab(tester);
    expect(await ring(), colors.accent);
    await pressTab(tester);
    expect(await ring(), colors.accent);
  });

  testWidgets('the selected chip has the ring, and a click shows none', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleChip(), size: _size);
    await clickOn(tester, _part('title'));
    await tester.pumpAndSettle();
    expect((await capturePixels(tester)).at(39, 54), colors.bg);

    await pumpAgendaItem(tester, sampleChip(isSelected: true), size: _size);
    await tester.pumpAndSettle();

    expect((await capturePixels(tester)).at(39, 54), colors.accent);
  });

  testWidgets('a chip pops as a block does', (tester) async {
    await pumpAgendaItem(tester, sampleChip(isPopping: true), size: _size);

    expect(
      tester.getRect(_part('box')).width,
      moreOrLessEquals(13 * 1.4, epsilon: 0.01),
    );
    await tester.pumpAndSettle();
  });
}
