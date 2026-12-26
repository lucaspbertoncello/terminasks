import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../pixels/capture_pixels.dart';
import '../pixels/compare_colors.dart';
import 'find_look_part.dart';
import 'look_part.dart';
import 'text_differences.dart';
import 'today_look.dart';

// In pixels, for each side of a part and for the place of a point.
const double _placeSlack = 1;

// Of the 255 of each channel.
const int _photoSlack = 3;

/// Compares the screen with [look] in [tone]: one line for each part accepted
/// by [covers] that differs, with all that differs in it. Empty when it looks
/// the same.
///
/// A part may be drawn elsewhere: [shiftOf] says how far from today's place. Its
/// letters may stand lower in it: [lettersDownOf] says how many rows, and one
/// more or one less differs. It says null when their row tells nothing. What
/// comes after other words in a line may be more to a side, or wider:
/// [sideSlackOf] says how many pixels beyond what any part may.
///
/// With [within], the parts are only looked for in what has this key.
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
  int? Function(String path)? lettersDownOf,
  double Function(String path)? sideSlackOf,
  Key? within,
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
    final differences = switch (findLookPart(
      tester,
      look,
      path,
      within: within,
    )) {
      [] => ['is not on the screen'],
      [final found] => [
        ..._placeDifferences(
          part.rect.shift(shift),
          found.rect,
          sideSlack: sideSlackOf?.call(path) ?? 0,
        ),
        ...textDifferences(
          part,
          found,
          photo,
          shift: shift,
          lettersDown: lettersDownOf == null ? 0 : lettersDownOf(path),
          tone: tone,
        ),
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

List<String> _placeDifferences(
  Rect place,
  Rect found, {
  required double sideSlack,
}) {
  return [
    for (final (side, now, today, slack) in [
      ('left', found.left, place.left, sideSlack),
      ('top', found.top, place.top, 0),
      ('width', found.width, place.width, sideSlack),
      ('height', found.height, place.height, 0),
    ])
      if ((now - today).abs() > _placeSlack + slack + precisionErrorTolerance)
        '$side is ${now.toStringAsFixed(2)}, not ${today.toStringAsFixed(2)}',
  ];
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
  if (around.any((pixel) => isCloseColor(pixel.color, color, _photoSlack))) {
    return null;
  }
  final found = around.where((pixel) => pixel.at == (x, y)).firstOrNull;
  return '${probe.side} at ($x, $y) is '
      '${found == null ? 'off the screen' : colorCode(found.color)}, '
      'not ${colorCode(color)}';
}
