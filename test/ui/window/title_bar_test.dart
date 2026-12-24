import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/window/title_bar.dart';
import 'package:terminasks/ui/window/window_button.dart';
import 'package:terminasks/ui/window/window_glyph_painter.dart';

import '../../support/fake_app_window.dart';
import '../../support/oracle.dart';

const List<String> _pieces = ['titleBar', 'brand', 'brandMark', 'brandName'];

final Finder _glyphs = find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is WindowGlyphPainter,
);

void main() {
  for (final tone in Tone.values) {
    testWidgets('each piece is where it is today, in ${tone.code}', (
      tester,
    ) async {
      final today = oracleLayout(tone);
      await pumpInWindow(tester, const TitleBar(), tone: tone);

      for (final name in _pieces) {
        expect(
          tester.getRect(_piece(name)),
          rectMoreOrLessEquals(today[name] ?? Rect.zero, epsilon: 1),
          reason: name,
        );
      }
    });

    testWidgets('it has the ground and the line of ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await pumpInWindow(tester, const TitleBar(), tone: tone);

      expect(
        _piece('titleBar'),
        paints
          ..rect(color: colors.bg1)
          ..path(
            color: colors.line,
            includes: const [Offset(0.5, 40.5), Offset(1919.5, 40.5)],
            excludes: const [Offset(960, 39.5), Offset(960, 41.5)],
          ),
      );
    });
  }

  testWidgets('it is 40 px and the line, and the buttons end at the corner', (
    tester,
  ) async {
    await pumpInWindow(tester, const TitleBar());

    expect(
      tester.getRect(_piece('titleBar')),
      const Rect.fromLTWH(0, 0, 1920, 41),
    );
    expect(_buttonRects(tester), const [
      Rect.fromLTWH(1782, 0, 46, 40),
      Rect.fromLTWH(1828, 0, 46, 40),
      Rect.fromLTWH(1874, 0, 46, 40),
    ]);
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('its boxes fill whole pixels on a screen at $pixelRatio', (
      tester,
    ) async {
      await pumpInWindow(tester, const TitleBar(), pixelRatio: pixelRatio);

      final boxes = [
        tester.getRect(_piece('titleBar')),
        tester.getRect(_piece('brandMark')),
        ..._buttonRects(tester),
        for (final glyph in _glyphs.evaluate())
          tester.getRect(find.byWidget(glyph.widget)),
      ];
      expect(boxes, hasLength(8));
      for (final box in boxes) {
        for (final side in [box.left, box.top, box.right, box.bottom]) {
          final physical = side * pixelRatio;
          expect(physical, moreOrLessEquals(physical.roundToDouble()));
        }
      }
    });
  }

  testWidgets(
    'on the Mac the buttons are of the system and the brand makes room',
    (tester) async {
      await pumpInWindow(tester, const TitleBar());

      expect(find.byType(WindowButton), findsNothing);
      expect(tester.getTopLeft(_piece('brand')), const Offset(78, 8));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'on Windows and Linux the buttons are ours',
    (tester) async {
      await pumpInWindow(tester, const TitleBar());

      expect(find.byType(WindowButton), findsNWidgets(3));
      expect(tester.getTopLeft(_piece('brand')), const Offset(16, 8));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('dragging the empty part or the brand moves the window', (
    tester,
  ) async {
    final window = await pumpInWindow(tester, const TitleBar());
    final places = [
      const Offset(960, 20),
      tester.getCenter(_piece('brandMark')),
      tester.getCenter(_piece('brandName')),
    ];

    for (final place in places) {
      window.calls.clear();
      await tester.dragFrom(
        place,
        const Offset(30, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kDoubleTapMinTime);
      expect(window.calls, ['startDragging'], reason: '$place');
    }
  });

  testWidgets('a double click on the brand maximizes', (tester) async {
    final window = await pumpInWindow(tester, const TitleBar());
    final brand = tester.getCenter(_piece('brandName'));

    await tester.tapAt(brand, kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapMinTime);
    await tester.tapAt(brand, kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapMinTime);

    expect(window.calls, ['toggleMaximized']);
  });

  testWidgets('a click on close acts at once', (tester) async {
    final window = await pumpInWindow(tester, const TitleBar());

    await tester.tap(
      find.byType(WindowButton).last,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(window.calls, ['close']);
  });

  testWidgets('dragging a button does not move the window', (tester) async {
    final window = await pumpInWindow(tester, const TitleBar());

    await tester.drag(
      find.byType(WindowButton).first,
      const Offset(-300, 0),
      kind: PointerDeviceKind.mouse,
    );

    expect(window.calls, isEmpty);
  });
}

Finder _piece(String name) => find.byKey(ValueKey(name));

List<Rect> _buttonRects(WidgetTester tester) {
  final buttons = find.byType(WindowButton);
  return [for (var i = 0; i < 3; i++) tester.getRect(buttons.at(i))];
}
