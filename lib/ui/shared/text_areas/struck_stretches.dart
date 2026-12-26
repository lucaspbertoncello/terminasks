import 'package:flutter/painting.dart';

/// A stretch of a text with a line across it: the units from [start] up to
/// [end], and the color of the line, or null when nothing gives it.
typedef StruckStretch = ({int start, int end, Color? color});

/// The stretches of [text] whose style asks for a line across them.
List<StruckStretch> struckStretches(TextSpan text) {
  final stretches = <StruckStretch>[];
  var at = 0;
  void visit(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span is! TextSpan) {
      return;
    }
    final start = at;
    at += span.text?.length ?? 0;
    final line = style.decoration ?? TextDecoration.none;
    if (at > start && line.contains(TextDecoration.lineThrough)) {
      stretches.add((
        start: start,
        end: at,
        color: style.decorationColor ?? style.color,
      ));
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(text, const TextStyle());
  return stretches;
}

/// [text] with no line of the engine over, under or across it.
TextSpan withoutLines(TextSpan text) {
  return TextSpan(
    text: text.text,
    style: (text.style ?? const TextStyle()).copyWith(
      decoration: TextDecoration.none,
    ),
    children: [
      for (final child in text.children ?? const <InlineSpan>[])
        child is TextSpan ? withoutLines(child) : child,
    ],
  );
}
