import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_themed.dart';

/// Two categories with the longest name that one may have.
final List<Category> _longNames = [
  for (final letter in ['a', 'b'])
    Category(id: letter, name: letter * 24, color: CategoryColor.blue),
];

void main() {
  testWidgets('tells how many tasks are shown only while something is '
      'filtered', (tester) async {
    final shown = await pumpFilterBar(tester);
    expect(filterPart('filterCount'), findsNothing);

    shown.filter.value = BoardFilter.empty.toggled(FilterFacet.category, 'cli');
    await tester.pump();

    expect(find.text('1 de 12'), findsOneWidget);
    expect(styleOf(tester, '1 de 12')?.color, clayPalette(Tone.dark).fg2);
  });

  testWidgets('taking the filters away also closes the open list', (
    tester,
  ) async {
    final shown = await pumpFilterBar(
      tester,
      filter: BoardFilter.empty.toggled(FilterFacet.category, 'cli'),
    );
    shown.openFacet.value = (facet: FilterFacet.status, isByKeyboard: false);
    await tester.pumpAndSettle();

    // As a screen reader does it, with no press that would close the list.
    tester.semantics.tap(find.semantics.byLabel('resetar'));
    await tester.pumpAndSettle();

    expect(shown.asks, ['close', 'clear all']);
    expect(filterList, findsNothing);
  });

  testWidgets('writes the arrow of each button in the faintest ink', (
    tester,
  ) async {
    await pumpFilterBar(tester);

    final arrows = tester.widgetList<TerminalGlyph>(find.byType(TerminalGlyph));

    expect(
      arrows.map((arrow) => arrow.color),
      List.filled(4, clayPalette(Tone.dark).fg3),
    );
  });

  testWidgets('a category of 24 letters fits in the list', (tester) async {
    await pumpFilterBar(tester, categories: _longNames);

    await clickOn(tester, filterButton(FilterFacet.category));
    await tester.pumpAndSettle();

    final list = tester.getRect(filterList);
    final name = tester.getRect(find.text('+${'a' * 24}'));
    final count = tester.getRect(
      find.descendant(of: filterOption(1), matching: filterPart('count')),
    );
    expect(name.width, greaterThan(190));
    expect(name.right, lessThanOrEqualTo(count.left));
    expect(count.right, lessThanOrEqualTo(list.right));
    expect(list.width, greaterThan(232));
  });

  testWidgets('cuts a long choice at 260 px', (tester) async {
    await pumpFilterBar(
      tester,
      categories: _longNames,
      filter: BoardFilter.empty
          .toggled(FilterFacet.category, 'a')
          .toggled(FilterFacet.category, 'b'),
    );

    final value = find.text('+${'a' * 24}, +${'b' * 24}');
    final room = find.descendant(
      of: filterButton(FilterFacet.category),
      matching: filterPart('value'),
    );

    expect(tester.getSize(room).width, 260);
    expect(tester.widget<Text>(value).overflow, TextOverflow.ellipsis);
  });

  testWidgets('a window of 980 px cuts the bar at its side', (tester) async {
    await pumpFilterBar(tester, physicalSize: const Size(980, 640));
    final clear = tester.getRect(filterPart('clearFilters'));
    expect(clear.right, greaterThan(980));

    final photo = await capturePixels(tester);

    // The border of `resetar` is painted up to 16 px from the side.
    final bg = clayPalette(Tone.dark).bg;
    final top = clear.top.round();
    expect(isCloseColor(photo.at(970, top), bg, 1), isFalse);
  });

  testWidgets('nothing of it is painted past the right side of its room', (
    tester,
  ) async {
    final bg = clayPalette(Tone.dark).bg;
    await pumpThemed(
      tester,
      RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: bg,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              height: 36,
              child: testFilterBar(newFilterBar()),
            ),
          ),
        ),
      ),
    );

    final photo = await capturePixels(tester);

    // The button of the priority goes from before this side to after it.
    final button = tester.getRect(filterButton(FilterFacet.priority));
    expect(button.left, lessThan(298));
    expect(button.right, greaterThan(302));
    final top = button.top.round();
    expect(isCloseColor(photo.at(298, top), bg, 1), isFalse);
    expect(isCloseColor(photo.at(302, top), bg, 1), isTrue);
  });

  testWidgets('the cut takes nothing of the ring of what is at the left', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    shown.search.requestFocus();
    await tester.pumpAndSettle();
    final box = tester.getRect(filterPart('search'));

    final photo = await capturePixels(tester);

    final bg = clayPalette(Tone.dark).bg;
    final column = box.center.dx.round();
    for (final row in [box.top.round() - 2, box.bottom.round() + 1]) {
      expect(isCloseColor(photo.at(column, row), bg, 1), isFalse);
    }
  });

  for (final ratio in [1.25, 1.5, 1.75]) {
    testWidgets('its keys and arrows start on whole pixels at $ratio', (
      tester,
    ) async {
      await pumpFilterBar(tester, pixelRatio: ratio);

      for (final part in [find.byType(KeyCap), find.byType(TerminalGlyph)]) {
        for (var index = 0; index < part.evaluate().length; index++) {
          final at = tester.getTopLeft(part.at(index)) * ratio;
          expect(at.dx, moreOrLessEquals(at.dx.roundToDouble(), epsilon: 0.01));
          expect(at.dy, moreOrLessEquals(at.dy.roundToDouble(), epsilon: 0.01));
        }
      }
    });
  }
}
