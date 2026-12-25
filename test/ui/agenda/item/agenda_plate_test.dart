import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/input/show_tooltip.dart';
import '../../../support/oracle/measured_moment.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/color_slack.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

const Size _chip = Size(300, 28);
const ({int start, int end}) _hours = (start: 840, end: 900);

Finder _part(String key) => find.byKey(ValueKey(key));

void main() {
  final colors = clayPalette(Tone.dark);
  final agenda = TerminalTints(colors, Tone.dark).agenda;

  for (final outcome in AgendaOutcome.values) {
    testWidgets('the plate of ${outcome.name} is its color and its drawing', (
      tester,
    ) async {
      await pumpAgendaItem(
        tester,
        samplePlate(outcome: outcome, span: _hours),
        size: const Size(300, 41),
      );
      final icon = tester.getRect(_part('icon'));
      expect(icon, const Rect.fromLTWH(183, 53, 15, 15));

      final photo = await capturePixels(tester);

      expect(
        photo.at(43, 60),
        isSameColorAs(
          agenda.plateGround(outcome, isHovered: false),
          threshold: colorSlack,
        ),
      );
      final ink = agenda.plateInk(outcome);
      expect([
        for (var x = 183; x < 198; x++)
          for (var y = 53; y < 68; y++)
            if (isCloseColor(photo.at(x, y), ink, 2)) (x, y),
      ], isNotEmpty);
    });
  }

  testWidgets('a plate of a strip is a chip, and one of the hours, a block', (
    tester,
  ) async {
    await pumpAgendaItem(tester, samplePlate(), size: _chip);
    expect(_part('chip:t1'), findsOneWidget);

    await pumpAgendaItem(tester, samplePlate(span: _hours), size: _chip);
    expect(_part('block:t1'), findsOneWidget);
  });

  testWidgets('the tooltip of a plate of the hours says them', (tester) async {
    await pumpAgendaItem(tester, samplePlate(span: _hours), size: _chip);

    await showTooltip(tester, tester.getCenter(_part('icon')));

    expect(find.text('Comprar pão · feita · 14:00–15:00'), findsOneWidget);
  });

  testWidgets('the one of a strip has no hours', (tester) async {
    await pumpAgendaItem(
      tester,
      samplePlate(outcome: AgendaOutcome.skipped),
      size: _chip,
    );

    await showTooltip(tester, tester.getCenter(_part('icon')));

    expect(find.text('Comprar pão · pulada'), findsOneWidget);
  });

  for (final (name, span) in [('the hours', _hours), ('a strip', null)]) {
    testWidgets('the screen reader hears the card of the task on a plate of '
        '$name', (tester) async {
      await pumpAgendaItem(tester, samplePlate(span: span), size: _chip);

      expect(
        find.semantics.byLabel(
          taskLabel(bread(), now: measuredMoment, category: null),
        ),
        findsOne,
      );
    });

    testWidgets('the mouse over a plate of $name is the one that clicks', (
      tester,
    ) async {
      await pumpAgendaItem(tester, samplePlate(span: span), size: _chip);
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(_part('icon')));

      expect(cursorOfMouse(), SystemMouseCursors.click);
    });
  }

  testWidgets('in the hours, a click opens, and Space and Enter are left to '
      'the agenda', (tester) async {
    final calls = <String>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(
      tester,
      samplePlate(span: _hours, focusNode: focus, calls: calls),
      size: _chip,
    );

    await pressTab(tester);
    expect(focus.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(calls, isEmpty);
    await clickOn(tester, _part('icon'));

    expect(calls, ['open']);
  });

  testWidgets('in a strip, it is a button', (tester) async {
    final calls = <String>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(
      tester,
      samplePlate(focusNode: focus, calls: calls),
      size: _chip,
    );

    await pressTab(tester);
    expect(hasFocus(tester, _part('chip:t1')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await clickOn(tester, _part('icon'));

    expect(calls, ['open', 'open', 'open']);
  });

  for (final (name, span) in [('the hours', _hours), ('a strip', null)]) {
    testWidgets('a plate of $name has the ring of the keyboard and of the '
        'selection', (tester) async {
      await pumpAgendaItem(tester, samplePlate(span: span), size: _chip);
      Future<Color> ring() async {
        await tester.pumpAndSettle();
        return (await capturePixels(tester)).at(39, 54);
      }

      expect(await ring(), colors.bg);
      await pressTab(tester);
      expect(await ring(), colors.accent);

      await pumpAgendaItem(
        tester,
        samplePlate(span: span, isSelected: true),
        size: _chip,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(await ring(), colors.accent);
    });
  }
}
