import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/drag/size_in_hand.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/look/agenda_state.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_agenda.dart';

final Color _accent = clayPalette(Tone.dark).accent;

final Day _friday = Day(2026, 12, 25);

Finder _part(String key) => find.byKey(ValueKey(key));

/// How many of the rows from [top] to [bottom] have the line of the border, two
/// pixels from [x] on, and nothing more.
int _litRows(ScreenPixels photo, double x, double top, double bottom) {
  final left = x.round();
  final inside = [photo.column(left), photo.column(left + 1)];
  final after = photo.column(left + 2);
  return [
    for (var y = top.round(); y < bottom.round(); y++)
      if (inside.every((column) => column[y] == _accent) && after[y] != _accent)
        y,
  ].length;
}

void main() {
  for (final isInHeader in [true, false]) {
    final name = isInHeader ? 'header' : 'hours';
    testWidgets('with the mouse on it in the $name, a line of two pixels goes '
        'from the top to the bottom of the $name only', (tester) async {
      await pumpAgenda(tester, agendaState('agendaEmpty'), scroll: 0);
      final header = tester.getRect(_part('header:${_friday.code}'));
      final hours = tester.getRect(_part('column:${_friday.code}'));
      final bottom = tester.getRect(_part('agenda')).bottom - 1;
      final mouse = await addMouse(tester);

      final x = header.left;
      final y = isInHeader ? header.center.dy : hours.top + 20;
      await mouse.moveTo(Offset(x, y));
      await tester.pumpAndSettle();

      final photo = await capturePixels(tester);
      int litIn(double top, double bottom) => _litRows(photo, x, top, bottom);
      final headerRows = litIn(header.top, header.bottom);
      final hourRows = litIn(hours.top, bottom);
      expect(headerRows, isInHeader ? 40 : 0);
      expect(hourRows, isInHeader ? 0 : bottom.round() - hours.top.round());
    });
  }

  testWidgets('the line comes and goes in 140 ms', (tester) async {
    await pumpAgenda(tester, agendaState('agenda'));
    final border = borderBefore(tester, _friday);
    final mouse = await addMouse(tester);
    Future<Color> color() async =>
        (await capturePixels(tester)).at(border.dx.round(), border.dy.round());
    final line = await color();

    await mouse.moveTo(border);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(await color(), isNot(anyOf(line, _accent)));
    await tester.pump(const Duration(milliseconds: 60));
    expect(await color(), isNot(_accent));
    await tester.pump(const Duration(milliseconds: 10));
    expect(await color(), _accent);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(await color(), isNot(anyOf(line, _accent)));
    await tester.pump(const Duration(milliseconds: 60));
    expect(await color(), isNot(line));
    await tester.pump(const Duration(milliseconds: 10));
    expect(await color(), line);
  });
}
