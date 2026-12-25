import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/month_grid/month_grid.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Day _today = Day(2026, 12, 24);
final Day _chosen = Day(2026, 12, 10);
final TerminalColors _colors = clayPalette(Tone.dark);

Finder _cell(String code) => find.byKey(ValueKey('day:$code'));

/// Shows the grid of December of 2026 in the width of the menu of the week.
Future<void> _pumpGrid(
  WidgetTester tester, {
  Color? Function(Day day)? dotOf,
  FocusNode? Function(Day day)? focusOf,
  ValueChanged<Day>? onChoose,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 282,
        child: MonthGrid(
          month: _today,
          chosen: _chosen,
          today: _today,
          labelOf: dayAndMonth,
          dotOf: dotOf,
          focusOf: focusOf,
          onChoose: onChoose ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('each day is under the name of its weekday, in weeks of 32 px', (
    tester,
  ) async {
    await _pumpGrid(tester);

    expect(tester.getRect(_cell('2026-12-01')).topLeft, const Offset(41, 32));
    // A Sunday, and the Monday after it.
    expect(tester.getRect(_cell('2026-12-06')).right, 282);
    expect(tester.getRect(_cell('2026-12-07')).topLeft, const Offset(0, 64));
    for (final (code, index) in [('2026-12-07', 0), ('2026-12-24', 3)]) {
      final name = tester.getRect(find.byKey(ValueKey('weekday:$index')));
      expect(tester.getRect(_cell(code)).left, name.left);
    }
  });

  testWidgets('today is green, the chosen day has the accent, and the mouse '
      'changes neither of their letters', (tester) async {
    await _pumpGrid(tester);
    final mouse = await addMouse(tester);
    expect(styleOf(tester, '24')?.color, _colors.green);
    expect(styleOf(tester, '24')?.fontWeight, FontWeight.w700);
    expect(groundOf(tester, _cell('2026-12-10')), _colors.accent);
    expect(styleOf(tester, '11')?.color, _colors.fg2);

    for (final (code, ground, ink) in [
      ('2026-12-24', _colors.bg3, _colors.green),
      ('2026-12-10', _colors.accent, _colors.onAccent),
      ('2026-12-11', _colors.bg3, _colors.fg),
    ]) {
      await mouse.moveTo(tester.getCenter(_cell(code)));
      await tester.pumpAndSettle();

      expect(groundOf(tester, _cell(code)), ground, reason: code);
      expect(styleOf(tester, code.substring(8))?.color, ink, reason: code);
    }
  });

  testWidgets('the light of the mouse comes little by little', (tester) async {
    await _pumpGrid(tester);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_cell('2026-12-11')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));

    final ink = styleOf(tester, '11')?.color;
    expect(ink, isNot(_colors.fg));
    expect(ink, isNot(_colors.fg2));
  });

  testWidgets('a day with a dot has it 3 px above its foot, in the middle', (
    tester,
  ) async {
    await _pumpGrid(
      tester,
      dotOf: (day) => day == _today ? _colors.violet : null,
    );

    final dot = tester.getRect(find.byKey(const ValueKey('dot')));
    final cell = tester.getRect(_cell('2026-12-24'));
    expect(dot.size, const Size(4, 4));
    expect(dot.bottom, cell.bottom - 3);
    expect(dot.center.dx, moreOrLessEquals(cell.center.dx, epsilon: 1));
    expect(groundOf(tester, find.byKey(const ValueKey('dot'))), _colors.violet);
  });

  testWidgets('a click and Enter choose a day, and who uses the grid may give '
      'the focus to one', (tester) async {
    final chosen = <Day>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _pumpGrid(
      tester,
      focusOf: (day) => day == _today ? focus : null,
      onChoose: chosen.add,
    );

    await tester.tap(_cell('2026-12-31'));
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(chosen, [Day(2026, 12, 31), _today]);
  });
}
