import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../pixels/capture_pixels.dart';
import 'find_look_part.dart';
import 'look_part.dart';
import 'today_look.dart';
import 'written_text.dart';

// In pixels, for each side of a part and for the place of a point.
const double _placeSlack = 1;

// Of the 255 of each channel. A photo rounds more than a style does.
const int _photoSlack = 3;
const int _inkSlack = 1;

// The file has two decimal places.
const double _opacitySlack = 0.005;

// Geist Mono does not have them: they are drawn, never written.
final RegExp _drawnGlyphs = RegExp('[▾✓]');

/// Compares the screen with [look] in [tone]: one line for each part accepted
/// by [covers] that differs, with all that differs in it. Empty when it looks
/// the same.
///
/// A part may be drawn elsewhere: [shiftOf] says how far from today's place.
/// The screen has to be inside [capturedKey], with one physical pixel in each
/// logical one. The radius of the corners is not compared.
///
/// Throws an [ArgumentError] when [covers] accepts no part.
Future<List<String>> lookDifferences(
  WidgetTester tester,
  TodayLook look, {
  required Tone tone,
  required bool Function(String path) covers,
  Offset Function(String path)? shiftOf,
}) async {
  final covered = [
    for (final MapEntry(key: path, value: part) in look.parts.entries)
      if (covers(path)) (path, part),
  ];
  if (covered.isEmpty) {
    throw ArgumentError.value(covers, 'covers', 'It accepts no part');
  }
  final photo = await capturePixels(tester);
  final lines = <String>[];
  for (final (path, part) in covered) {
    final shift = shiftOf?.call(path) ?? Offset.zero;
    final differences = switch (findLookPart(tester, look, path)) {
      [] => ['is not on the screen'],
      [final found] => [
        ..._placeDifferences(part.rect.shift(shift), found.rect),
        ..._textDifferences(part, found, tone),
        for (final probe in part.probes)
          ?_probeDifference(probe, photo, shift, tone),
      ],
      final all => ['is on the screen ${all.length} times'],
    };
    if (differences.isNotEmpty) {
      lines.add('$path: ${differences.join('; ')}');
    }
  }
  return lines;
}

List<String> _placeDifferences(Rect place, Rect found) {
  return [
    for (final (side, now, today) in [
      ('left', found.left, place.left),
      ('top', found.top, place.top),
      ('width', found.width, place.width),
      ('height', found.height, place.height),
    ])
      if ((now - today).abs() > _placeSlack + precisionErrorTolerance)
        '$side is ${now.toStringAsFixed(2)}, not ${today.toStringAsFixed(2)}',
  ];
}

/// What differs in the text of [part], in its letters and in how much of it is
/// seen.
List<String> _textDifferences(LookPart part, FoundPart found, Tone tone) {
  final text = part.text;
  final today = _written(text ?? '');
  final now = withoutSpaces(found.runs.map((run) => run.text).join());
  final letters = cutText(found.runs, _written(part.own ?? text ?? ''));
  return [
    if (text != null && now != today) 'text is "$now", not "$today"',
    // A set: the stretches of the same text often differ in the same way.
    ...{
      for (final run in letters) ..._letterDifferences(part, run.style, tone),
    },
    // From the letters: something inside the part may fade them.
    ...{
      if (letters.isEmpty) ?_opacityDifference(part, found.box),
      for (final run in letters) ?_opacityDifference(part, run.box),
    },
  ];
}

String _written(String text) {
  return withoutSpaces(text).replaceAll(_drawnGlyphs, '');
}

List<String> _letterDifferences(LookPart part, TextStyle style, Tone tone) {
  final weight = (style.fontWeight ?? FontWeight.normal).value;
  final color = style.color;
  final ink = part.inkIn(tone);
  final decoration = style.decoration ?? TextDecoration.none;
  final isStruck = decoration.contains(TextDecoration.lineThrough);
  return [
    if (style.fontSize != part.size)
      'size is ${style.fontSize}, not ${part.size}',
    if (weight != part.weight) 'weight is $weight, not ${part.weight}',
    if (ink != null && (color == null || !_isClose(color, ink, _inkSlack)))
      'ink is ${_hex(color)}, not ${_hex(ink)}',
    if (isStruck != part.isStruck) 'struck is $isStruck, not ${part.isStruck}',
  ];
}

String? _opacityDifference(LookPart part, RenderObject drawing) {
  var opacity = 1.0;
  for (RenderObject? at = drawing; at != null; at = at.parent) {
    opacity *= switch (at) {
      RenderOpacity(:final opacity) => opacity,
      RenderAnimatedOpacityMixin(:final opacity) => opacity.value,
      _ => 1,
    };
  }
  const slack = _opacitySlack + precisionErrorTolerance;
  return (opacity - part.opacity).abs() <= slack
      ? null
      : 'opacity is ${opacity.toStringAsFixed(2)}, '
            'not ${part.opacity.toStringAsFixed(2)}';
}

String? _probeDifference(
  LookProbe probe,
  ScreenPixels photo,
  Offset shift,
  Tone tone,
) {
  final color = tone == Tone.dark ? probe.dark : probe.light;
  if (color == null) {
    return null;
  }
  final at = probe.at + shift;
  final (x, y) = (at.dx.round(), at.dy.round());
  final reach = _placeSlack.toInt();
  final around = [
    for (var i = max(0, x - reach); i <= min(photo.width - 1, x + reach); i++)
      for (final (row, found) in photo.column(i).indexed)
        if ((row - y).abs() <= reach) (at: (i, row), color: found),
  ];
  if (around.any((pixel) => _isClose(pixel.color, color, _photoSlack))) {
    return null;
  }
  final found = around.where((pixel) => pixel.at == (x, y)).firstOrNull;
  return '${probe.side} at ($x, $y) is '
      '${found == null ? 'off the screen' : _hex(found.color)}, '
      'not ${_hex(color)}';
}

/// Whether no channel of [one] is more than [slack] away from [other].
bool _isClose(Color one, Color other, int slack) {
  final (a, b) = (one.toARGB32(), other.toARGB32());
  return [0, 8, 16, 24].every((channel) {
    return ((a >> channel & 0xFF) - (b >> channel & 0xFF)).abs() <= slack;
  });
}

String _hex(Color? color) {
  if (color == null) {
    return 'none';
  }
  final digits = color.toARGB32().toRadixString(16).padLeft(8, '0');
  final opacity = digits.startsWith('ff') ? '' : digits.substring(0, 2);
  return '#${digits.substring(2)}$opacity'.toUpperCase();
}
