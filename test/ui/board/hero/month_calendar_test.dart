import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/hero/month_calendar.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_themed.dart';

final Day _today = Day(2026, 12, 24);
final _colors = clayPalette(Tone.dark);

Finder _day(int day) => find.byKey(ValueKey('day:2026-12-$day'));

Finder _part(String name) => find.byKey(ValueKey(name));

TerminalGlyphShape _shapeOf(WidgetTester tester, String arrow) {
  final glyph = find.descendant(
    of: _part(arrow),
    matching: find.byType(TerminalGlyph),
  );
  return tester.widget<TerminalGlyph>(glyph).shape;
}

Color? _dotOf(WidgetTester tester, int day) {
  final dot = find.descendant(of: _day(day), matching: _part('dot'));
  return dot.evaluate().isEmpty ? null : groundOf(tester, dot);
}

Future<void> _pump(
  WidgetTester tester, {
  Day? openDay,
  Map<Day, DayMark> marks = const {},
  ValueChanged<Day>? onMonth,
  ValueChanged<Day>? onOpen,
  double pixelRatio = 1,
}) {
  final focus = FocusNode();
  addTearDown(focus.dispose);
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: MonthCalendar(
        month: Day(2026, 12, 1),
        openDay: openDay ?? _today,
        today: _today,
        marks: marks,
        dayFocus: focus,
        onMonth: onMonth ?? (_) {},
        onOpen: onOpen ?? (_) {},
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('it is 34 characters wide, the border of its list included', (
    tester,
  ) async {
    await _pump(tester);

    // The border, 1 px at each side, is of the list.
    expect(tester.getSize(find.byType(MonthCalendar)).width, 304);
    expect(find.text('dezembro de 2026'), findsOneWidget);
  });

  testWidgets('it is read as the dialog that chooses the date', (tester) async {
    await _pump(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Escolher data')),
      isSemantics(role: SemanticsRole.dialog),
    );
  });

  testWidgets('each day is read as its date and what is open there', (
    tester,
  ) async {
    await _pump(tester, marks: {_today: (openCount: 9, lateCount: 2)});

    expect(
      tester.getSemantics(_day(24)),
      isSemantics(label: '24 de dezembro, 9 em aberto'),
    );
    expect(tester.getSemantics(_day(23)), isSemantics(label: '23 de dezembro'));
  });

  testWidgets('a day with something open has a dot, red when one is late', (
    tester,
  ) async {
    await _pump(
      tester,
      marks: {
        Day(2026, 12, 25): (openCount: 1, lateCount: 0),
        Day(2026, 12, 26): (openCount: 3, lateCount: 1),
      },
    );

    expect(_dotOf(tester, 25), _colors.fg3);
    expect(_dotOf(tester, 26), _colors.red);
    expect(_dotOf(tester, 27), isNull);
  });

  testWidgets('with the 23 open, today is green and has no ground', (
    tester,
  ) async {
    await _pump(tester, openDay: Day(2026, 12, 23));

    final number = find.descendant(of: _day(24), matching: find.text('24'));
    final style = tester.renderObject<RenderParagraph>(number).text.style;
    expect(style?.color, _colors.green);
    expect(style?.fontWeight, FontWeight.w700);
    expect(groundOf(tester, _day(24)), isNull);
    expect(groundOf(tester, _day(23)), _colors.accent);
  });

  testWidgets('the arrows ask for the month before and the month after', (
    tester,
  ) async {
    final asked = <Day>[];
    await _pump(tester, onMonth: asked.add);

    await tester.tap(_part('previous'));
    await tester.tap(_part('next'));

    expect(asked, [Day(2026, 11, 1), Day(2027, 1, 1)]);
    expect(find.bySemanticsLabel('Mês anterior'), findsOneWidget);
    expect(find.bySemanticsLabel('Próximo mês'), findsOneWidget);
  });

  testWidgets('the triangle of each arrow points where it goes', (
    tester,
  ) async {
    await _pump(tester);

    expect(_shapeOf(tester, 'previous'), TerminalGlyphShape.previous);
    expect(_shapeOf(tester, 'next'), TerminalGlyphShape.next);
  });

  testWidgets('an arrow is a triangle in fg3 on a button of 28, which lights '
      'under the mouse', (tester) async {
    await _pump(tester);
    final glyph = find.descendant(
      of: _part('next'),
      matching: find.byType(TerminalGlyph),
    );
    Color? ink() => DefaultTextStyle.of(tester.element(glyph)).style.color;
    expect(tester.getSize(_part('next')), const Size.square(28));
    expect(tester.getCenter(glyph), tester.getCenter(_part('next')));
    expect(ink(), _colors.fg3);
    expect(groundOf(tester, _part('next')), isNull);

    await (await addMouse(tester)).moveTo(tester.getCenter(_part('next')));
    await tester.pumpAndSettle();

    expect(ink(), _colors.fg);
    expect(groundOf(tester, _part('next')), _colors.bg3);
  });

  testWidgets('a press on a day asks to open it', (tester) async {
    final asked = <Day>[];
    await _pump(tester, onOpen: asked.add);

    await tester.tap(_day(30));

    expect(asked, [Day(2026, 12, 30)]);
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('its boxes are on whole pixels at $pixelRatio', (tester) async {
      await _pump(tester, pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(_part('previous')),
        tester.getRect(_part('next')),
        tester.getRect(_day(24)),
        tester.getRect(_day(27)),
      ], pixelRatio);
    });
  }
}
