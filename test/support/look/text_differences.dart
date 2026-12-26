import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../pixels/capture_pixels.dart';
import '../pixels/compare_colors.dart';
import 'find_look_part.dart';
import 'letters_baseline.dart';
import 'look_part.dart';
import 'written_text.dart';

// Of the 255 of each channel. A style rounds less than a photo does.
const int _inkSlack = 1;

// The file has two decimal places.
const double _opacitySlack = 0.005;

// In pixels. Letters stand on whole rows, and the parts around them may not.
const double _baselineSlack = 0.75;

// They go below the row of the letters, and each system draws their foot in its
// own way.
final RegExp _brackets = RegExp(r'[\[\]()]');

// Its bar loses more ink than its foot, and each system draws it on a row.
const String _loneFour = '4';

// Geist Mono does not have them: they are drawn, never written.
final RegExp _missingLetters = RegExp('[▾✓]');

/// What differs in the text of [part], which is [shift] away from its place in
/// today's app: in its letters, in the row on which they stand, which is
/// [lettersDown] rows below today's or, when it is null, tells nothing, and in
/// how much of it is seen.
List<String> textDifferences(
  LookPart part,
  FoundPart found,
  ScreenPixels photo, {
  required Offset shift,
  required int? lettersDown,
  required Tone tone,
}) {
  final text = part.text;
  final today = withoutSpaces(text ?? '');
  final now = withoutSpaces(found.runs.map((run) => run.text).join());
  final letters = cutText(found.runs, part.own ?? text ?? '');
  final written = letters.where((run) => !run.isDrawn);
  return [
    if (text != null && now != today) 'text is "$now", not "$today"',
    for (final run in found.runs)
      if (!run.isDrawn && run.text.contains(_missingLetters))
        '"${run.text}" is written, not drawn',
    // A set: the stretches of the same text often differ in the same way.
    ...{for (final run in letters) ..._letterDifferences(part, run, tone)},
    // From the letters: something inside the part may fade them.
    ...{
      if (letters.isEmpty) ?_opacityDifference(part, found.box),
      for (final run in letters) ?_opacityDifference(part, run.box),
    },
    if (lettersDown != null &&
        written.isNotEmpty &&
        _standsAsToday(written.first))
      ?_baselineDifference(
        part,
        lettersBaseline(photo, written.first),
        down: shift.dy + lettersDown,
        partMoved: found.rect.top - part.rect.shift(shift).top,
      ),
  ];
}

/// Whether the row on which [run] stands tells something: today's app was
/// measured on Windows.
bool _standsAsToday(WrittenRun run) {
  return run.text != _loneFour &&
      (Platform.isWindows || !run.text.contains(_brackets));
}

/// What differs in the row on which the letters of [part] stand, which had to be
/// [down] pixels below today's, now that the part is [partMoved] pixels lower
/// than it had to be: neither in the window nor in the part are they there.
String? _baselineDifference(
  LookPart part,
  int? row, {
  required double down,
  required double partMoved,
}) {
  final baseline = part.baseline;
  // Another system may lose the same ink in two rows, which tells nothing.
  if (baseline == null || (row == null && !Platform.isWindows)) {
    return null;
  }
  final expected = baseline + down;
  if (row != null) {
    final moved = row - expected;
    if (min(moved.abs(), (moved - partMoved).abs()) <= _baselineSlack) {
      return null;
    }
  }
  return 'letters stand on row ${row ?? 'none'}, not ${expected.round()}';
}

List<String> _letterDifferences(LookPart part, WrittenRun run, Tone tone) {
  final style = run.style;
  final weight = (style.fontWeight ?? FontWeight.normal).value;
  final color = style.color;
  final ink = part.inkIn(tone);
  final decoration = style.decoration ?? TextDecoration.none;
  final isStruck = decoration.contains(TextDecoration.lineThrough);
  return [
    if (!run.isDrawn && style.fontSize != part.size)
      'size is ${style.fontSize}, not ${part.size}',
    if (!run.isDrawn && weight != part.weight)
      'weight is $weight, not ${part.weight}',
    if (ink != null && (color == null || !isCloseColor(color, ink, _inkSlack)))
      'ink is ${colorCode(color)}, not ${colorCode(ink)}',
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
