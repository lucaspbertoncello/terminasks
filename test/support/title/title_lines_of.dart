import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_lines.dart';

/// The lines of [text], in which every letter, and the ellipsis, is [letter]
/// wide.
List<String> titleLinesOf(
  String text, {
  required double width,
  required double letter,
  bool splitsWords = true,
  int? maxLines,
  bool fillsLine = false,
}) {
  return titleLines(
    text,
    edges: [for (var at = 0; at <= text.characters.length; at++) at * letter],
    width: width,
    ellipsis: letter,
    splitsWords: splitsWords,
    maxLines: maxLines,
    fillsLine: fillsLine,
  ).lines;
}
