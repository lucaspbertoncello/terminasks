import 'dart:ui' show PictureRecorder;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';
import 'package:terminasks/ui/window/window_glyph_painter.dart';

const Color _ink = Color(0xFF55534C);

void main() {
  test('minimize is a line in the middle', () async {
    expect(await _draw(WindowGlyph.minimize), [
      '..........',
      '..........',
      '..........',
      '..........',
      '..........',
      '##########',
      '..........',
      '..........',
      '..........',
      '..........',
    ]);
  });

  test('maximize is a square', () async {
    expect(await _draw(WindowGlyph.maximize), [
      '##########',
      '#........#',
      '#........#',
      '#........#',
      '#........#',
      '#........#',
      '#........#',
      '#........#',
      '#........#',
      '##########',
    ]);
  });

  test('restore is a square with another one behind', () async {
    expect(await _draw(WindowGlyph.restore), [
      '..########',
      '..#......#',
      '########.#',
      '#......#.#',
      '#......#.#',
      '#......#.#',
      '#......#.#',
      '#......###',
      '#......#..',
      '########..',
    ]);
  });

  test('close is a cross from corner to corner', () async {
    final rows = await _draw(WindowGlyph.close);

    for (var i = 0; i < 10; i++) {
      expect(rows[i][i], isNot('.'), reason: 'down, at $i');
      expect(rows[i][9 - i], isNot('.'), reason: 'up, at $i');
    }
    expect(rows.first.substring(3, 7), '....');
    expect([for (final row in rows) row[0]].sublist(3, 7), everyElement('.'));
  });

  for (final pixelRatio in [1.25, 1.5, 1.75, 2.0]) {
    test('the straight ones have no blurred pixel at $pixelRatio', () async {
      for (final glyph in [
        WindowGlyph.minimize,
        WindowGlyph.maximize,
        WindowGlyph.restore,
      ]) {
        final rows = await _draw(glyph, pixelRatio: pixelRatio);
        expect(rows.join(), contains('#'), reason: glyph.name);
        expect(rows.join(), isNot(contains('+')), reason: glyph.name);
      }
    });
  }

  test('it is drawn again only when something changes', () {
    final metrics = _metrics(1);
    final painter = WindowGlyphPainter(
      glyph: WindowGlyph.maximize,
      color: _ink,
      metrics: metrics,
    );

    WindowGlyphPainter changed({
      WindowGlyph glyph = WindowGlyph.maximize,
      Color color = _ink,
      TerminalMetrics? metrics,
    }) {
      return WindowGlyphPainter(
        glyph: glyph,
        color: color,
        metrics: metrics ?? painter.metrics,
      );
    }

    expect(changed().shouldRepaint(painter), isFalse);
    expect(changed(glyph: WindowGlyph.restore).shouldRepaint(painter), isTrue);
    expect(
      changed(color: const Color(0xFFFFFFFF)).shouldRepaint(painter),
      isTrue,
    );
    expect(changed(metrics: _metrics(1.25)).shouldRepaint(painter), isTrue);
  });
}

TerminalMetrics _metrics(double pixelRatio) {
  return TerminalMetrics(
    pixelRatio: pixelRatio,
    typography: TerminalTypography(font: AppFont.geist),
  );
}

/// The physical pixels of [glyph] at 10 px: `#` full, `+` partly covered and
/// `.` empty.
Future<List<String>> _draw(WindowGlyph glyph, {double pixelRatio = 1}) async {
  final metrics = _metrics(pixelRatio);
  final side = metrics.snap(10);
  final pixels = (side * pixelRatio).round();

  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(pixelRatio);
  WindowGlyphPainter(
    glyph: glyph,
    color: _ink,
    metrics: metrics,
  ).paint(canvas, Size.square(side));
  final picture = recorder.endRecording();
  final image = await picture.toImage(pixels, pixels);
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  if (data == null) {
    throw StateError('The engine returned no pixels.');
  }

  return [
    for (var y = 0; y < pixels; y++)
      [
        for (var x = 0; x < pixels; x++)
          switch (data.getUint8((y * pixels + x) * 4 + 3)) {
            0 => '.',
            255 => '#',
            _ => '+',
          },
      ].join(),
  ];
}
