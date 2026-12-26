import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// How many physical pixels Chrome gives to a border of 1, 1.5 and 2 px, at
/// each scale of the screen.
final Map<double, ({int one, int oneAndHalf, int two})> _strokes = {
  1: (one: 1, oneAndHalf: 1, two: 2),
  1.25: (one: 1, oneAndHalf: 1, two: 2),
  1.5: (one: 1, oneAndHalf: 2, two: 3),
  1.75: (one: 1, oneAndHalf: 2, two: 3),
  2: (one: 2, oneAndHalf: 3, two: 4),
};

void main() {
  group('stroke', () {
    for (final MapEntry(key: scale, value: pixels) in _strokes.entries) {
      test('is a whole number of pixels at a scale of $scale', () {
        final metrics = _metricsAt(scale);

        expect(metrics.stroke(1) * scale, closeTo(pixels.one, 1e-9));
        expect(metrics.stroke(1.5) * scale, closeTo(pixels.oneAndHalf, 1e-9));
        expect(metrics.stroke(2) * scale, closeTo(pixels.two, 1e-9));
        expect(metrics.hairline, metrics.stroke(1));
      });
    }

    test('is never thinner than one pixel', () {
      expect(_metricsAt(1).stroke(0.4), 1);
    });
  });

  group('snap', () {
    test('keeps what already falls on a pixel', () {
      expect(_metricsAt(1).snap(34), 34);
      expect(_metricsAt(1).snap(40), 40);
      expect(_metricsAt(1.25).snap(40), 40);
    });

    test('moves to the nearest pixel, up or down', () {
      expect(_metricsAt(1.25).snap(34), closeTo(34.4, 1e-9));
      expect(_metricsAt(1.25).snap(33), closeTo(32.8, 1e-9));
    });
  });

  test(
    'insetIn is the room above what is in the middle, inside the border',
    () {
      expect(_metricsAt(1).insetIn(36, size: 20), 7);
      // 3.5 pixels, which become 4.
      expect(_metricsAt(1).insetIn(35, size: 28), 3);
      // 45 and 25 pixels: 10 above, and one is the border.
      expect(_metricsAt(1.25).insetIn(36, size: 20) * 1.25, closeTo(9, 1e-9));
    },
  );

  group('wholeWithin', () {
    test('keeps a room of whole pixels, also one that comes a hair short', () {
      expect(_metricsAt(1).wholeWithin(80), 80);
      for (var pixels = 40; pixels <= 80; pixels++) {
        expect(
          _metricsAt(1.75).wholeWithin(pixels / 1.75) * 1.75,
          closeTo(pixels, 1e-9),
          reason: '$pixels pixels',
        );
      }
    });

    test('leaves out the pixel that does not fit whole', () {
      expect(_metricsAt(1).wholeWithin(80.7), 80);
      // 100.375 and 100.875 pixels.
      expect(_metricsAt(1.25).wholeWithin(80.3) * 1.25, closeTo(100, 1e-9));
      expect(_metricsAt(1.25).wholeWithin(80.7) * 1.25, closeTo(100, 1e-9));
    });

    test('is nothing in less than a pixel', () {
      expect(_metricsAt(1.25).wholeWithin(0.5), 0);
      expect(_metricsAt(1).wholeWithin(0), 0);
    });

    test('has no end in a room that has none', () {
      expect(_metricsAt(1.25).wholeWithin(double.infinity), double.infinity);
    });
  });

  test('the bar at the top is 40 px, in whole pixels', () {
    expect(_metricsAt(1).titleBar, 40);
    expect(_metricsAt(1.25).titleBar, 40);
    // 66.8 physical pixels, which become 67.
    expect(_metricsAt(1.67).titleBar * 1.67, closeTo(67, 1e-9));
  });

  test('knows the width of a character in the two sizes of text', () {
    expect(_metricsAt(1).bodyCharacter, closeTo(9, 0.05));
    expect(_metricsAt(1).smallCharacter, closeTo(7.8, 0.05));
  });
}

TerminalMetrics _metricsAt(double scale) {
  return TerminalMetrics(
    pixelRatio: scale,
    typography: TerminalTypography(font: AppFont.geist),
  );
}
