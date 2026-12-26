import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/text_areas/render_text_with_areas.dart';
import 'package:terminasks/ui/shared/title/render_title.dart';

final RegExp _spaces = RegExp(r'\s');

/// A stretch of text on the screen, all in one [style].
final class WrittenRun {
  /// Creates the stretch [text], which begins at [start] in the text of [box].
  const WrittenRun({
    required this.box,
    required this.start,
    required this.text,
    required this.style,
    this.isDrawn = false,
  });

  /// What draws it.
  final RenderBox box;

  /// How many characters of [box] come before it.
  final int start;

  /// What it says.
  final String text;

  /// Its style, with everything that it inherits. What is drawn has only a
  /// color.
  final TextStyle style;

  /// Whether it is a glyph that this app draws in the place of a letter.
  final bool isDrawn;
}

/// [text] without any space.
String withoutSpaces(String text) => text.replaceAll(_spaces, '');

/// Everything that is written inside [part], in the order of the components,
/// with the glyphs that are drawn. What is offstage does not count.
List<WrittenRun> writtenRuns(Element part) {
  final runs = <WrittenRun>[];
  void visit(Element element) {
    if (element is RenderObjectElement) {
      runs.addAll(_runsOf(element.renderObject));
    }
    element.debugVisitOnstageChildren(visit);
  }

  visit(part);
  return runs;
}

/// The stretches of [runs], cut where needed, in which [text] is written for
/// the first time, whatever the spaces. Empty when it is not there.
List<WrittenRun> cutText(List<WrittenRun> runs, String text) {
  final letters = [
    for (final run in runs)
      for (var at = 0; at < run.text.length; at++)
        if (withoutSpaces(run.text[at]).isNotEmpty) (run: run, at: at),
  ];
  final wanted = withoutSpaces(text);
  final start = letters
      .map((letter) => letter.run.text[letter.at])
      .join()
      .indexOf(wanted);
  if (wanted.isEmpty || start < 0) {
    return const [];
  }
  final places = <WrittenRun, List<int>>{};
  for (final (:run, :at) in letters.skip(start).take(wanted.length)) {
    places.putIfAbsent(run, () => []).add(at);
  }
  return [
    for (final MapEntry(key: run, value: places) in places.entries)
      WrittenRun(
        box: run.box,
        start: run.start + places.first,
        text: run.text.substring(places.first, places.last + 1),
        style: run.style,
        isDrawn: run.isDrawn,
      ),
  ];
}

List<WrittenRun> _runsOf(RenderObject drawing) {
  return switch (drawing) {
    RenderParagraph(:final text) => runsIn(text, drawing),
    RenderEditable(:final text?) => runsIn(text, drawing),
    RenderTextWithAreas(:final text) => runsIn(text, drawing),
    // Whole, as the page of today's app has it, even when it is cut.
    RenderTitle(:final text, :final style) => [
      WrittenRun(box: drawing, start: 0, text: text, style: style),
    ],
    RenderCustomPaint(painter: GlyphPainter(:final shape, :final color)) => [
      WrittenRun(
        box: drawing,
        start: 0,
        text: _letterOf(shape),
        style: TextStyle(color: color),
        isDrawn: true,
      ),
    ],
    _ => const [],
  };
}

/// The letter that today's app has where this one draws [shape]; empty when it
/// draws it too, and says it with a word.
String _letterOf(TerminalGlyphShape shape) {
  return switch (shape) {
    TerminalGlyphShape.expand || TerminalGlyphShape.expandBody => '▾',
    TerminalGlyphShape.check => '✓',
    TerminalGlyphShape.forward => '→',
    TerminalGlyphShape.close => '×',
    // Today's app draws these too.
    TerminalGlyphShape.loop ||
    TerminalGlyphShape.folder ||
    TerminalGlyphShape.note ||
    TerminalGlyphShape.doneMark ||
    TerminalGlyphShape.lateClock ||
    TerminalGlyphShape.skippedDash ||
    TerminalGlyphShape.previous ||
    TerminalGlyphShape.next => '',
  };
}

/// The stretches of [text], which [box] draws, each with the whole of its style.
List<WrittenRun> runsIn(InlineSpan text, RenderBox box) {
  final runs = <WrittenRun>[];
  var start = 0;
  void visit(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span is! TextSpan) {
      // A component takes the place of one character.
      start++;
      return;
    }
    final text = span.text ?? '';
    if (text.isNotEmpty) {
      runs.add(WrittenRun(box: box, start: start, text: text, style: style));
      start += text.length;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(text, const TextStyle());
  return runs;
}
