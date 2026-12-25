import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/week/day_tab.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/pump/pump_week.dart';

final Finder _tab = find.byKey(const ValueKey('day:2026-12-24'));
final Finder _dot = find.byKey(const ValueKey('dot'));
final _colors = clayPalette(Tone.dark);
final _tints = TerminalTints(_colors, Tone.dark);

void main() {
  testWidgets('under the mouse it takes a ground and a brighter name', (
    tester,
  ) async {
    await _pump(tester, isOpen: false, isToday: false);
    expect(groundOf(tester, _tab), isNull);
    expect(_nameColor(tester), _colors.fg2);

    await (await addMouse(tester)).moveTo(tester.getCenter(_tab));
    await tester.pumpAndSettle();

    expect(groundOf(tester, _tab), _colors.bg3);
    expect(_nameColor(tester), _colors.fg);
  });

  testWidgets('with reduced motion it is lit at once', (tester) async {
    await _pump(tester, isOpen: false, isToday: false, isMotionReduced: true);

    await (await addMouse(tester)).moveTo(tester.getCenter(_tab));
    await tester.pump();

    expect(groundOf(tester, _tab), _colors.bg3);
    expect(_nameColor(tester), _colors.fg);
  });

  testWidgets('it takes 200 ms to be lit', (tester) async {
    await _pump(tester, isOpen: false, isToday: false);

    await (await addMouse(tester)).moveTo(tester.getCenter(_tab));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(groundOf(tester, _tab), isNot(_colors.bg3));
    expect(_nameColor(tester), isNot(_colors.fg));

    await tester.pump(const Duration(milliseconds: 21));
    expect(groundOf(tester, _tab), _colors.bg3);
    expect(_nameColor(tester), _colors.fg);
  });

  testWidgets('the open one does not change with the mouse', (tester) async {
    await _pump(tester, isOpen: true, isToday: false);

    await (await addMouse(tester)).moveTo(tester.getCenter(_tab));
    await tester.pumpAndSettle();

    expect(groundOf(tester, _tab), isNull);
    expect(_nameColor(tester), _colors.onAccent);
    expect(styleOf(tester, '24')!.color, _colors.onAccent);
  });

  testWidgets('today has a green star, in the ink of the accent when it is '
      'open', (tester) async {
    await _pump(tester, isOpen: false, isToday: true);
    expect(_starStyle(tester).color, _colors.green);
    expect(_starStyle(tester).fontWeight, FontWeight.w700);

    await (await addMouse(tester)).moveTo(tester.getCenter(_tab));
    await tester.pumpAndSettle();
    expect(_starStyle(tester).color, _colors.green);

    await _pump(tester, isOpen: true, isToday: true);
    await tester.pumpAndSettle();
    expect(_starStyle(tester).color, _colors.onAccent);
  });

  testWidgets('a day that is not today has no star', (tester) async {
    await _pump(tester, isOpen: false, isToday: false);

    expect(find.text('qui'), findsOneWidget);
    expect(find.textContaining('*'), findsNothing);
  });

  for (final (name, isOpen, mark, color) in [
    ('open tasks', false, (openCount: 2, lateCount: 0), _colors.fg3),
    ('a late task', false, (openCount: 2, lateCount: 1), _colors.red),
    ('open tasks', true, (openCount: 2, lateCount: 0), _colors.onAccent),
    ('a late task', true, (openCount: 1, lateCount: 1), _tints.lateDotOnAccent),
  ]) {
    testWidgets('the dot of $name on ${isOpen ? 'the open' : 'another'} day '
        'has its color', (tester) async {
      await _pump(tester, isOpen: isOpen, isToday: false, mark: mark);

      expect(tester.getSize(_dot), const Size(6, 6));
      expect(groundOf(tester, _dot), color);
    });
  }

  testWidgets('with nothing open there is no dot', (tester) async {
    await _pump(tester, isOpen: false, isToday: false);

    expect(_dot, findsNothing);
  });

  testWidgets('a press tells whoever holds it', (tester) async {
    var presses = 0;
    await _pump(
      tester,
      isOpen: false,
      isToday: false,
      onPressed: () => presses++,
    );

    await tester.tap(_tab);

    expect(presses, 1);
  });
}

Color? _nameColor(WidgetTester tester) {
  return tester
      .renderObject<RenderParagraph>(find.textContaining('qui'))
      .text
      .style!
      .color;
}

TextStyle _starStyle(WidgetTester tester) {
  final text = tester
      .renderObject<RenderParagraph>(find.textContaining('qui'))
      .text;
  late TextStyle star;
  text.visitChildren((span) {
    if (span is TextSpan && span.text == '*') {
      star = span.style!;
    }
    return true;
  });
  return star;
}

Future<void> _pump(
  WidgetTester tester, {
  required bool isOpen,
  required bool isToday,
  DayMark? mark,
  VoidCallback? onPressed,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    isMotionReduced: isMotionReduced,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 93,
        height: 28,
        child: DayTab(
          day: measuredDay,
          mark: mark,
          isOpen: isOpen,
          isToday: isToday,
          isCompact: false,
          onPressed: onPressed ?? () {},
        ),
      ),
    ),
  );
}
