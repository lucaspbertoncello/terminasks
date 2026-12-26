import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_filter_list.dart';
import '../../../support/pump/pump_heatmap_tools.dart';

final Finder _button = toolsPart('categories');

/// Tabs to the button of the categories, after the arrows and the options.
Future<void> _reachButton(WidgetTester tester) async {
  for (var step = 0; step < 10; step++) {
    await pressTab(tester);
  }
}

void main() {
  testWidgets('its key is categories, with no key of the board around it', (
    tester,
  ) async {
    await pumpHeatmapTools(tester);

    expect(_button, findsOneWidget);
    expect(toolsPart('filter:category'), findsNothing);
  });

  testWidgets('a click opens the list with the focus on todas', (tester) async {
    final shown = await pumpHeatmapTools(tester);

    await clickOn(tester, _button);
    await tester.pumpAndSettle();

    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    expect(shown.asks, ['open']);
  });

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.debugName} opens the list with the focus on todas', (
      tester,
    ) async {
      await pumpHeatmapTools(tester);
      await _reachButton(tester);

      await pressAndSettle(tester, key);

      expect(hasFocus(tester, filterOption(0)), isTrue);
    });
  }

  testWidgets('arrow down on the button is not its own: it goes up, and the '
      'list stays closed', (tester) async {
    final heard = <LogicalKeyboardKey>[];
    final shown = await pumpHeatmapTools(tester, onKeyAbove: heard.add);
    await _reachButton(tester);
    heard.clear();

    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);

    expect(heard, [LogicalKeyboardKey.arrowDown]);
    expect(filterList, findsNothing);
    expect(shown.asks, isEmpty);
  });

  testWidgets('in the list the arrows walk and go around', (tester) async {
    await pumpHeatmapTools(tester);
    await clickOn(tester, _button);
    await tester.pumpAndSettle();

    await pressAndSettle(tester, LogicalKeyboardKey.arrowUp);
    expect(hasFocus(tester, filterOption(6)), isTrue);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    expect(hasFocus(tester, filterOption(1)), isTrue);
  });

  testWidgets('choosing does not close it, and the focus stays on the line', (
    tester,
  ) async {
    final shown = await pumpHeatmapTools(tester);
    await clickOn(tester, _button);
    await tester.pumpAndSettle();
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);

    await pressAndSettle(tester, LogicalKeyboardKey.enter);

    expect(shown.asks.last, 'toggle cli');
    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, filterOption(1)), isTrue);

    await clickOn(tester, filterOption(0));
    await tester.pumpAndSettle();

    expect(shown.asks.last, 'clear');
    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('Esc closes it and gives the focus back to the button', (
    tester,
  ) async {
    final shown = await pumpHeatmapTools(tester);
    await clickOn(tester, _button);
    await tester.pumpAndSettle();

    await pressAndSettle(tester, LogicalKeyboardKey.escape);

    expect(filterList, findsNothing);
    expect(hasFocus(tester, _button), isTrue);
    expect(shown.asks.last, 'close');
  });

  testWidgets('a click outside closes it', (tester) async {
    final shown = await pumpHeatmapTools(tester);
    await clickOn(tester, _button);
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(1500, 800));
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(shown.asks.last, 'close');
  });

  testWidgets('another click on the button closes it', (tester) async {
    final shown = await pumpHeatmapTools(tester);
    await clickOn(tester, _button);
    await tester.pumpAndSettle();

    await clickOn(tester, _button);
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(shown.asks, ['open', 'close']);
  });

  testWidgets('with the list open and no mouse on it, the button is not lit '
      'and its arrow does not turn, and the screen reader hears that it is '
      'open', (tester) async {
    final shown = await pumpHeatmapTools(tester);
    final colors = clayPalette(Tone.dark);
    final arrow = find.descendant(
      of: _button,
      matching: find.byType(TerminalGlyph),
    );
    final closed = tester.getTopLeft(arrow);
    expect(tester.getSemantics(_button), isSemantics(isExpanded: false));

    shown.openFacet.value = (facet: FilterFacet.category, isByKeyboard: false);
    await tester.pumpAndSettle();

    expect(filterList, findsOneWidget);
    expect(groundOf(tester, _button), isNull);
    expect(borderOf(tester, _button), colors.line);
    expect(tester.getTopLeft(arrow), closed);
    expect(tester.getSemantics(_button), isSemantics(isExpanded: true));
  });

  testWidgets('a choice lights the button at once, as today, which draws the '
      'bar again', (tester) async {
    final shown = await pumpHeatmapTools(tester);
    final colors = clayPalette(Tone.dark);
    final tints = TerminalTints(colors, Tone.dark);

    shown.choice.value = shown.choice.value.copyWith(
      filter: BoardFilter.empty.toggled(FilterFacet.category, 'est'),
    );
    await tester.pump();

    expect(borderOf(tester, _button), tints.activeFilterBorder);
    expect(groundOf(tester, _button), tints.activeFilterGround);
  });
}
