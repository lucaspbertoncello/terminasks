import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_lines.dart';
import 'package:terminasks/ui/shared/title/title_wrap.dart';

// The part of its size that a letter of most fonts of the app is wide.
const double _letterPart = 0.6;

/// The lines of [text], in which every letter, and the ellipsis, is [letter]
/// wide and [letterSize] high, on a screen with [pixelRatio].
List<String> titleLinesOf(
  String text, {
  required double width,
  required double letter,
  double? letterSize,
  double pixelRatio = 1,
  bool splitsWords = true,
  int? maxLines,
  bool fillsLine = false,
}) {
  return titleLines(
    text,
    edges: [for (var at = 0; at <= text.characters.length; at++) at * letter],
    width: width,
    ellipsis: letter,
    letterSize: letterSize ?? letter / _letterPart,
    pixelRatio: pixelRatio,
    wrap: TitleWrap(
      splitsWords: splitsWords,
      maxLines: maxLines,
      fillsLine: fillsLine,
    ),
  ).lines;
}
