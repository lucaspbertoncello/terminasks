import 'dart:ui' show PictureRecorder;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/pixels/ink.dart';

void main() {
  const typography = TerminalTypography();
  test('the lines are of 24 and 20 px', () {
    expect(TerminalTypography.bodyLine, 24);
    expect(TerminalTypography.smallLine, 20);
  });

  // `baseline`: how far below the top of a line of today's app Chrome lets its
  // letters stand.
  final styles = {
    'body': (
      typography.body,
      size: 15.0,
      line: 24,
      baseline: 17,
      FontWeight.w400,
    ),
    'small': (
      typography.small,
      size: 13.0,
      line: 20,
      baseline: 14,
      FontWeight.w400,
    ),
    'block': (
      typography.block,
      size: 13.0,
      line: 18,
      baseline: 13,
      FontWeight.w400,
    ),
    'smallField': (
      typography.smallField,
      size: 13.0,
      line: 20,
      baseline: 15,
      FontWeight.w400,
    ),
    'notice': (
      typography.notice,
      size: 13.0,
      line: 17,
      baseline: 13,
      FontWeight.w400,
    ),
    'title': (
      typography.title,
      size: 16.0,
      line: 24,
      baseline: 17,
      FontWeight.w600,
    ),
  };

  for (final MapEntry(key: name, value: expected) in styles.entries) {
    final (style, :size, :line, :baseline, weight) = expected;
    group(name, () {
      test('is drawn in the font of the app', () {
        expect(style.fontFamily, 'Geist Mono');
      });

      test('has its size, line and weight', () {
        expect(style.fontSize, size);
        expect(style.fontWeight, weight);
        expect(_layout(style, (painter) => painter.height), line);
      });

      test('stands where a browser puts it, on every line', () async {
        expect(await _baselines(style, 'H\nH\nH'), [
          for (var top = 0; top < 3 * line; top += line) top + baseline,
        ]);
      });

      test('splits the space of the line evenly', () {
        expect(style.leadingDistribution, TextLeadingDistribution.even);
      });

      test('turns ligatures off and asks for the slashed zero', () {
        expect(
          style.fontFeatures,
          unorderedEquals(const [
            FontFeature.disable('liga'),
            FontFeature.disable('clig'),
            FontFeature.disable('calt'),
            FontFeature.enable('zero'),
          ]),
        );
      });

      test('leaves the weight free to change', () {
        expect(style.fontVariations, isNull);
      });
    });
  }

  test('draws medium text with more ink than regular', () async {
    final regular = await _inkAt(FontWeight.w400);
    final medium = await _inkAt(FontWeight.w500);

    expect(medium / regular, greaterThanOrEqualTo(1.08));
  });

  test('does not thicken bold text twice', () async {
    final regular = await _inkAt(FontWeight.w400);
    final bold = await _inkAt(FontWeight.w700);

    expect(bold / regular, inInclusiveRange(1.08, 1.75));
  });

  test('ships the license of the font', () async {
    final license = await rootBundle.loadString(
      'assets/fonts/geist_mono/OFL.txt',
    );

    expect(license, contains('SIL OPEN FONT LICENSE'));
  });
}

Future<int> _inkAt(FontWeight weight) {
  return inkOf(const TerminalTypography().body.copyWith(fontWeight: weight));
}

/// The first row of pixels without ink under each line of [text].
Future<List<int>> _baselines(TextStyle style, String text) async {
  final recorder = PictureRecorder();
  final size = _layout(style, text: text, (painter) {
    painter.paint(Canvas(recorder), Offset.zero);
    return painter.size;
  });
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.ceil(), size.height.ceil());
  final pixels = await image.toByteData();
  final (width, height) = (image.width, image.height);
  image.dispose();
  picture.dispose();
  if (pixels == null) {
    throw StateError('The engine returned no pixels.');
  }
  bool hasInk(int row) =>
      Iterable<int>.generate(width)
          .any((x) => pixels.getUint8((row * width + x) * 4 + 3) > 127);
  return [
    for (var row = 1; row < height; row++)
      if (hasInk(row - 1) && !hasInk(row)) row,
  ];
}

T _layout<T>(
  TextStyle style,
  T Function(TextPainter painter) read, {
  String text = 'terminasks',
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final result = read(painter);
  painter.dispose();
  return result;
}
