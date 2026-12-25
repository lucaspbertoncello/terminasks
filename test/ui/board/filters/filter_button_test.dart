import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_filter_bar.dart';

final Finder _category = filterButton(FilterFacet.category);
final Finder _priority = filterButton(FilterFacet.priority);

final Finder _ring = find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint && widget.foregroundPainter is FocusRingPainter,
);

void main() {
  testWidgets('a click opens the list and another one closes it, with the '
      'focus on the button and no ring', (tester) async {
    final shown = await pumpFilterBar(tester);

    await clickOn(tester, _category);
    await tester.pumpAndSettle();
    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, _category), isTrue);
    expect(_ring, findsNothing);

    await clickOn(tester, _category);
    await tester.pumpAndSettle();
    expect(filterList, findsNothing);
    expect(hasFocus(tester, _category), isTrue);
    expect(shown.asks, ['open category', 'close']);
  });

  testWidgets('opening a list closes the other one', (tester) async {
    final shown = await pumpFilterBar(tester);
    await clickOn(tester, _category);
    await tester.pumpAndSettle();

    await clickOn(tester, _priority);
    await tester.pumpAndSettle();

    expect(filterList, findsOneWidget);
    expect(find.text('!alta'), findsOneWidget);
    expect(shown.openFacet.value?.facet, FilterFacet.priority);
    expect(hasFocus(tester, _priority), isTrue);
  });

  testWidgets('arrow down on the button opens the list and goes into it', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    await pressTab(tester);
    expect(hasFocus(tester, _category), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(shown.asks, ['open category by keyboard']);
    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('Enter on the button opens the list and stays on the button', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    await pressTab(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(shown.asks, ['open category']);
    expect(hasFocus(tester, _category), isTrue);
  });

  testWidgets('after the mouse opened it, arrow down goes into the list', (
    tester,
  ) async {
    await pumpFilterBar(tester);
    await clickOn(tester, _category);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('after the mouse opened it, Esc closes the list', (tester) async {
    await pumpFilterBar(tester);
    await clickOn(tester, _category);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(hasFocus(tester, _category), isTrue);
  });

  testWidgets('the arrow turns half a turn while the list is open', (
    tester,
  ) async {
    await pumpFilterBar(tester);
    final arrow = find.descendant(
      of: _category,
      matching: find.byType(TerminalGlyph),
    );
    Offset onScreen() => tester.getTopLeft(arrow);
    final closed = onScreen();

    await clickOn(tester, _category);
    await tester.pumpAndSettle();

    final turned = closed + tester.getSize(arrow).bottomRight(Offset.zero);
    expect(onScreen(), offsetMoreOrLessEquals(turned));
  });

  testWidgets('tells what is chosen, and counts from three on', (tester) async {
    await pumpFilterBar(
      tester,
      filter: BoardFilter.empty
          .toggled(FilterFacet.category, 'cli')
          .toggled(FilterFacet.category, 'tra')
          .toggled(FilterFacet.category, 'pes')
          .toggled(FilterFacet.priority, '3'),
    );
    final colors = clayPalette(Tone.dark);

    expect(styleOf(tester, '3 escolhidas')?.color, colors.fg);
    expect(styleOf(tester, '3 escolhidas')?.fontWeight, FontWeight.w600);
    expect(styleOf(tester, '!alta')?.color, colors.fg);
    expect(find.text('todos'), findsNWidgets(2));
  });

  testWidgets('tells the screen reader what it filters by and whether its '
      'list is open', (tester) async {
    await pumpFilterBar(
      tester,
      filter: BoardFilter.empty.toggled(FilterFacet.priority, '3'),
    );
    expect(
      tester.getSemantics(_priority),
      isSemantics(
        label: 'filtrar por prioridade: !alta',
        isButton: true,
        isExpanded: false,
      ),
    );

    await clickOn(tester, _priority);
    await tester.pumpAndSettle();

    expect(tester.getSemantics(_priority), isSemantics(isExpanded: true));
  });

  testWidgets('names to the screen reader every choice it counts', (
    tester,
  ) async {
    await pumpFilterBar(
      tester,
      filter: BoardFilter.empty
          .toggled(FilterFacet.category, 'cli')
          .toggled(FilterFacet.category, 'tra')
          .toggled(FilterFacet.category, 'pes'),
    );

    expect(
      tester.getSemantics(_category),
      isSemantics(
        label: 'filtrar por categoria: +clientes, +trabalho, +pessoal',
      ),
    );
  });
}
