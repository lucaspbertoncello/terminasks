import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_narrow_filter_bar.dart';

/// What Tab reaches, in the order of the line, and then what is beside it.
final List<Finder> _stops = [
  for (final facet in FilterFacet.values) filterButton(facet),
  filterPart('search'),
  filterPart('clearFilters'),
  find.byKey(const ValueKey('beside')),
];

final Widget _beside = Pressable(
  key: const ValueKey('beside'),
  onPressed: () {},
  semanticLabel: 'quadro',
  builder: (_, _) => const SizedBox.square(dimension: 36),
);

/// Which of [_stops] has the focus.
int _focused(WidgetTester tester) {
  return _stops.indexWhere((stop) => hasFocus(tester, stop));
}

/// Expects all of [part] in sight, with 4 px of the line around it.
void _expectWhole(WidgetTester tester, Finder part) {
  final rect = tester.getRect(part);
  expect(rect.left, greaterThanOrEqualTo(16), reason: '$part');
  expect(rect.right, lessThanOrEqualTo(narrowRoomEnd - 4), reason: '$part');
}

void main() {
  testWidgets('Tab goes through the line before what is beside it, and each '
      'stop is seen whole', (tester) async {
    await pumpNarrowFilterBar(tester, beside: _beside);

    for (var index = 0; index < _stops.length; index++) {
      await pressTab(tester);

      expect(_focused(tester), index);
      if (index < _stops.length - 1) {
        _expectWhole(tester, _stops[index]);
      }
    }
  });

  testWidgets('Shift and Tab go back through it, and each stop is seen whole', (
    tester,
  ) async {
    await pumpNarrowFilterBar(tester, beside: _beside);
    for (var index = 0; index < _stops.length; index++) {
      await pressTab(tester);
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var index = _stops.length - 2; index >= 0; index--) {
      await pressTab(tester);

      expect(_focused(tester), index);
      _expectWhole(tester, _stops[index]);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  });

  testWidgets('the search that gets the focus is seen whole, with its box', (
    tester,
  ) async {
    final shown = await pumpNarrowFilterBar(tester);
    expect(
      tester.getRect(filterPart('search')).right,
      greaterThan(narrowRoomEnd),
    );

    shown.search.requestFocus();
    await tester.pumpAndSettle();

    _expectWhole(tester, filterPart('search'));
  });

  testWidgets('the ring is not cut above, below nor at the ends of a line that '
      'rolls', (tester) async {
    await pumpNarrowFilterBar(tester);
    final accent = clayPalette(Tone.dark).accent;

    await pressTab(tester);
    var box = tester.getRect(_stops.first);
    var photo = await capturePixels(tester);
    final column = box.center.dx.round();
    for (final row in [box.top.round() - 3, box.bottom.round() + 2]) {
      expect(isCloseColor(photo.at(column, row), accent, 1), isTrue);
    }

    // Up to the fifth stop after it, the button that takes the filters away.
    for (var index = 1; index <= 5; index++) {
      await pressTab(tester);
    }
    await tester.pumpAndSettle();
    box = tester.getRect(filterPart('clearFilters'));
    photo = await capturePixels(tester);

    final end = box.right.round() + 2;
    expect(isCloseColor(photo.at(end, box.center.dy.round()), accent, 1), true);
  });
}
