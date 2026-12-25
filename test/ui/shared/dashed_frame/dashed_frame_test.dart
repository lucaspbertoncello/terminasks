import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/dashed_frame/dashed_frame.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_glyph.dart';
import '../../../support/pump/pump_themed.dart';

const Color _green = Color(0xFF00FF00);
const Key _child = ValueKey('child');
const double _radius = 6;

// Beyond the end of a dash the engine may leave a trace that no one sees.
const double _trace = 2 / 255;

void main() {
  for (final pixelRatio in [1.0, 1.25, 1.5]) {
    testWidgets('it is one physical pixel thick, on the edge of its box, at '
        '$pixelRatio', (tester) async {
      await _pump(tester, const Size(120, 60), pixelRatio: pixelRatio);
      final ink = await _inkOf(tester);

      final (width, height) = (
        (120 * pixelRatio).round(),
        (60 * pixelRatio).round(),
      );
      final corner = (_radius * pixelRatio).ceil();
      expect(
        {
          for (final (x, y) in ink.keys)
            if (x >= corner && x < width - corner) y,
        },
        {0, height - 1},
      );
      expect(
        {
          for (final (x, y) in ink.keys)
            if (y >= corner && y < height - corner) x,
        },
        {0, width - 1},
      );
      // Three parts of ink for two of nothing.
      final top = [
        for (var x = corner; x < width - corner; x++) ink[(x, 0)] ?? 0.0,
      ];
      final painted = top.reduce((sum, part) => sum + part);
      expect(painted / top.length, closeTo(0.6, 0.02));
    });
  }

  // Around these there is room for 69.3 dashes with their gaps, 69.7 and 86.8.
  for (final (size, pixelRatio, count) in [
    (const Size(120, 60), 1.0, 69),
    (const Size(121, 60), 1.0, 70),
    (const Size(120, 60), 1.25, 87),
  ]) {
    testWidgets('its dashes have 3 pixels and its gaps 2, also where the '
        'turn closes, around $size at $pixelRatio', (tester) async {
      await _pump(tester, size, pixelRatio: pixelRatio);

      final dashes = _drawnDashes().computeMetrics().toList();
      expect(dashes, hasLength(count));
      final ends = [
        for (final dash in dashes)
          (
            first: dash.getTangentForOffset(0)!.position * pixelRatio,
            last: dash.getTangentForOffset(dash.length)!.position * pixelRatio,
          ),
      ];
      for (final (index, dash) in dashes.indexed) {
        // Around a corner, the engine measures a hair more or less.
        final length = dash.length * pixelRatio;
        expect(length, closeTo(3, 0.25), reason: 'dash $index');
        final next = ends[(index + 1) % count].first;
        final gap = (next - ends[index].last).distance;
        expect(gap, closeTo(2, 0.25), reason: 'after $index');
      }
    });
  }

  testWidgets('it follows the round corners', (tester) async {
    await _pump(tester, const Size(120, 60));
    final ink = await _inkOf(tester);

    for (final (name, right, bottom) in [
      ('top left', false, false),
      ('top right', true, false),
      ('bottom left', false, true),
      ('bottom right', true, true),
    ]) {
      double at(int x, int y) {
        return ink[(right ? 119 - x : x, bottom ? 59 - y : y)] ?? 0;
      }

      expect([at(0, 0), at(1, 0), at(0, 1)], everyElement(0), reason: name);
      final turn = [
        for (var x = 1; x < 6; x++)
          for (var y = 1; y < 6; y++) at(x, y),
      ];
      expect(turn.reduce((sum, part) => sum + part), greaterThan(1));
    }
  });

  testWidgets('what it goes around stays inside its thickness', (tester) async {
    await _pump(tester, const Size(120, 60), pixelRatio: 1.25);

    expect(
      tester.getRect(find.byKey(_child)),
      rectMoreOrLessEquals(const Rect.fromLTRB(0.8, 0.8, 119.2, 59.2)),
    );
  });

  testWidgets('with nothing inside, it goes around the room it is given', (
    tester,
  ) async {
    await _pump(tester, const Size(120, 60), child: null);

    expect(boundsOf(await _inkOf(tester)), const Rect.fromLTWH(0, 0, 120, 60));
  });

  testWidgets('another color or another radius draws it again', (tester) async {
    await _pump(tester, const Size(120, 60));
    expect((await capturePixels(tester)).column(0), contains(glyphWhite));

    await _pump(tester, const Size(120, 60), color: _green);
    final pixels = await capturePixels(tester);
    expect(pixels.column(0), contains(_green));
    expect(pixels.column(0), isNot(contains(glyphWhite)));

    final before = await _inkOf(tester);
    await _pump(tester, const Size(120, 60), color: _green, radius: 12);
    expect((await _inkOf(tester)).keys.toSet(), isNot(before.keys.toSet()));
  });
}

/// Shows the frame in the corner of a black screen, around a box of [size].
Future<void> _pump(
  WidgetTester tester,
  Size size, {
  double pixelRatio = 1,
  Color color = glyphWhite,
  double radius = _radius,
  Widget? child = const SizedBox.expand(key: _child),
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: const Color(0xFF000000),
          child: SizedBox.fromSize(
            size: size,
            child: DashedFrame(color: color, radius: radius, child: child),
          ),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

/// The line that the frame draws, with a stretch for each dash.
Path _drawnDashes() {
  late final Path path;
  expect(
    find.byType(DashedFrame),
    paints..something((method, arguments) {
      if (method != #drawPath) {
        return false;
      }
      path = arguments.first as Path;
      return true;
    }),
  );
  return path;
}

Future<GlyphInk> _inkOf(WidgetTester tester) async {
  return (await glyphInk(tester))..removeWhere((_, part) => part <= _trace);
}
