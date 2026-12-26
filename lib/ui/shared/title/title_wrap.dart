import 'package:flutter/foundation.dart';

/// How a title is broken into lines.
@immutable
final class TitleWrap {
  /// Creates the way of a card: as many lines as it needs, a word that is wider
  /// than the line going on in the next one.
  const TitleWrap({
    this.maxLines,
    this.splitsWords = true,
    this.fillsLine = false,
    this.evensEnd = true,
  }) : assert(maxLines == null || maxLines > 0, 'A title has a line');

  /// How many lines it may have. A title that goes on ends in `…`.
  final int? maxLines;

  /// Whether a word that is wider than the line goes on in the next one, as in
  /// a card. Otherwise it is cut at the edge, as in the agenda.
  final bool splitsWords;

  /// Whether it is one line only, which takes as many letters as fit before
  /// `…`, as a browser cuts a line that does not wrap.
  final bool fillsLine;

  /// Whether the last lines are broken again so that a short word is not left
  /// alone on the last one, as `text-wrap: pretty` does for the titles of
  /// today's app. A text that is not a title has each line filled in turn.
  final bool evensEnd;

  @override
  bool operator ==(Object other) {
    return other is TitleWrap &&
        other.maxLines == maxLines &&
        other.splitsWords == splitsWords &&
        other.fillsLine == fillsLine &&
        other.evensEnd == evensEnd;
  }

  @override
  int get hashCode => Object.hash(maxLines, splitsWords, fillsLine, evensEnd);
}
