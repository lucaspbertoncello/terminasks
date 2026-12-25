import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/agenda_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/color_slack.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/agenda_items.dart';
import '../../../support/pump/pump_agenda.dart';
import '../../../support/pump/pump_agenda_item.dart';

/// Where the mouse was on each item that was measured under it, one at a time:
/// the part that it was on, and the item that changed.
const Map<String, String> _hovered = {
  'block:dinner/box': 'block:dinner',
  'block:run': 'block:run',
  'block:dentist': 'block:dentist',
  'block:books': 'block:books',
  'block:plants@2026-12-22': 'block:plants@2026-12-22',
  'chip:donate/box': 'chip:donate',
  'chip:reading@2026-12-23': 'chip:reading@2026-12-23',
};

Finder _part(String path) {
  final names = path.split('/');
  final item = find.byKey(ValueKey(names.first));
  if (names.length == 1) {
    return item;
  }
  return find.descendant(of: item, matching: find.byKey(ValueKey(names.last)));
}

/// The color in the middle of the left side of the border of the box, on a
/// screen of two physical pixels in each logical one, where the box is still
/// whole there when the mouse grows it.
Future<Color> _boxBorder(WidgetTester tester) async {
  final box = tester.getRect(find.byKey(const ValueKey('box')));
  final photo = await capturePixels(tester);
  return photo.at((box.left * 2).ceil(), (box.center.dy * 2).round());
}

void main() {
  final colors = clayPalette(Tone.dark);
  final agenda = TerminalTints(colors, Tone.dark).agenda;
  // Over at 14:36, when the tests are.
  final overdue = bread().copyWith(
    startTime: () => ClockTime(13, 0),
    endTime: ClockTime(14, 0),
  );
  final done = bread().copyWith(status: TaskStatus.done);
  final open = agenda.boxBorder(colors.violet, isDone: false);
  final kept = agenda.boxBorder(colors.violet, isDone: true);

  for (final (name, item, rest, hovered) in [
    (
      'an open block on time takes the color of the category',
      sampleBlock(category: house),
      open,
      colors.violet,
    ),
    (
      'an overdue block stays red',
      sampleBlock(task: overdue, category: house),
      colors.red,
      colors.red,
    ),
    (
      'a late chip stays red',
      sampleChip(category: house, isLate: true),
      colors.red,
      colors.red,
    ),
    (
      'an overdue chip stays red',
      sampleChip(task: overdue, category: house),
      colors.red,
      colors.red,
    ),
    (
      'a done block keeps its color',
      sampleBlock(task: done, category: house),
      kept,
      kept,
    ),
  ]) {
    testWidgets('under the mouse, the box of $name', (tester) async {
      Matcher color(Color of) => isSameColorAs(of, threshold: colorSlack);
      await pumpAgendaItem(tester, item, pixelRatio: 2);
      expect(await _boxBorder(tester), color(rest));
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(find.byKey(const ValueKey('box'))));
      await tester.pumpAndSettle();

      expect(await _boxBorder(tester), color(hovered));
    });
  }

  for (final tone in Tone.values) {
    testWidgets('each item under the mouse is the one of today, in '
        '${tone.code}', (tester) async {
      final state = agendaState('agendaHover');
      await pumpAgenda(tester, state, tone: tone, items: agendaItemsOf(state));
      final mouse = await addMouse(tester);

      for (final MapEntry(key: target, value: item) in _hovered.entries) {
        // Near its top, where the mouse was: the foot of the lowest blocks is
        // under the edge of the pane.
        final part = tester.getRect(_part(target));
        await mouse.moveTo(
          target.endsWith('box') ? part.center : part.topCenter.translate(0, 8),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(
          await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: (path) => path == item || path.startsWith('$item/'),
          ),
          isEmpty,
          reason: target,
        );
      }
    });
  }
}
