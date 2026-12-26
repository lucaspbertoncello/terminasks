import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/today_look.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_themed.dart';

/// The caps of the status bar. The arrows are left out: today they come from
/// another font, 7.16 px wide each.
const Map<String, String> _hints = {
  'hint:0/key:0': '[',
  'hint:0/key:1': ']',
  'hint:1/key:0': 'hjkl',
  'hint:2/key:0': 'shift',
  'hint:3/key:0': 'x',
  'hint:4/key:0': 'enter',
  'hint:5/key:0': 'n',
  'hint:6/key:0': '/',
  'hint:7/key:0': 'v',
  'hint:8/key:0': ':',
  'hint:9/key:0': '?',
};

final Finder _cap = find.byType(KeyCap);

void main() {
  for (final tone in Tone.values) {
    for (final MapEntry(key: path, value: name) in _hints.entries) {
      testWidgets('$path is the one of today, in ${tone.code}', (tester) async {
        final [hint, key] = path.split('/');

        final differences = await pumpAndCompare(
          tester,
          TodayLook.read('board'),
          KeyedSubtree(
            key: ValueKey(hint),
            child: KeyCap(name, key: ValueKey(key)),
          ),
          at: path,
          covers: {path},
          tone: tone,
        );

        expect(differences, isEmpty);
      });
    }
  }

  testWidgets('two arrows take 28 x 20', (tester) async {
    await _pump(tester, const KeyCap('←→'));

    expect(tester.getSize(_cap), const Size(28, 20));
  });

  for (final (:pixelRatio, :side) in [
    (pixelRatio: 1.25, side: 25),
    (pixelRatio: 1.75, side: 35),
  ]) {
    testWidgets('one letter takes no less than a square at $pixelRatio', (
      tester,
    ) async {
      await _pump(tester, const KeyCap('t'), pixelRatio: pixelRatio);

      final physical = tester.getSize(_cap) * pixelRatio;
      expect(physical.width, moreOrLessEquals(side.toDouble()));
      expect(physical.height, moreOrLessEquals(side.toDouble()));
    });
  }

  testWidgets('the name is in the middle', (tester) async {
    for (final name in ['t', 'shift']) {
      await _pump(tester, KeyCap(name));

      final cap = tester.getRect(_cap);
      final text = tester.getRect(find.text(name));
      expect(text.center.dx, moreOrLessEquals(cap.center.dx, epsilon: 0.5));
      // The border is one pixel thicker below.
      expect(text.center.dy, moreOrLessEquals(cap.center.dy - 0.5));
    }
  });

  for (final (:pixelRatio, :edge, :base) in [
    (pixelRatio: 1.0, edge: 1, base: 2),
    (pixelRatio: 1.25, edge: 1, base: 2),
    (pixelRatio: 1.5, edge: 1, base: 3),
    (pixelRatio: 2.0, edge: 2, base: 4),
  ]) {
    testWidgets('its border has $edge px, and $base below, at $pixelRatio', (
      tester,
    ) async {
      await _pump(tester, const KeyCap('hjkl'), pixelRatio: pixelRatio);

      expectWholePixels([tester.getRect(_cap)], pixelRatio);
      final box = _box(tester);
      expect(box.borderRadius, BorderRadius.circular(4));
      final border = box.border as Border;
      for (final side in [border.left, border.top, border.right]) {
        expect(side.width, moreOrLessEquals(edge / pixelRatio));
      }
      expect(border.bottom.width, moreOrLessEquals(base / pixelRatio));
    });
  }

  testWidgets('it takes the ink of the accent only when it is on it', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await _pump(tester, const KeyCap('n'));
    expect(_box(tester).color, colors.bg2);

    await _pump(tester, const KeyCap('n', isOnAccent: true));
    expect(_box(tester).color, colors.onAccent.withValues(alpha: 0.1));
  });
}

BoxDecoration _box(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _cap, matching: find.byType(DecoratedBox)),
  );
  return box.decoration as BoxDecoration;
}

Future<void> _pump(WidgetTester tester, KeyCap cap, {double pixelRatio = 1}) {
  return pumpThemed(
    tester,
    Align(alignment: Alignment.topLeft, child: cap),
    pixelRatio: pixelRatio,
  );
}
