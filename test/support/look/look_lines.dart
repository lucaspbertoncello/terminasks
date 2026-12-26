import 'dart:ui';

/// A line of the screen, of the line number `line` of the note: what it says,
/// where it starts and how wide it is.
typedef LookLine = ({int line, String text, Offset at, double width});

/// A stretch of a line of the note, and how its letters are in the dark tone.
typedef LookInk = ({
  int line,
  String text,
  Color ink,
  int weight,
  bool isStruck,
});

/// What is clicked in the text: `link` or `box`, with its word.
typedef LookArea = ({String kind, String text, Rect rect});

/// Reads the `lines` of a state of `notes_look.json`.
List<LookLine> lookLines(Object? json) => [
  for (final [line, text, x, y, width] in _entries(json))
    (
      line: line! as int,
      text: text! as String,
      at: Offset(_number(x), _number(y)),
      width: _number(width),
    ),
];

/// Reads the `inks` of a state of `notes_look.json`.
List<LookInk> lookInks(Object? json) => [
  for (final [line, text, ink, weight, ...strike] in _entries(json))
    (
      line: line! as int,
      text: text! as String,
      ink: Color(int.parse('FF${(ink! as String).substring(1)}', radix: 16)),
      weight: weight! as int,
      isStruck: strike.contains('strike'),
    ),
];

/// Reads the `areas` of a state of `notes_look.json`.
List<LookArea> lookAreas(Object? json) => [
  for (final [kind, text, rect] in _entries(json))
    (kind: kind! as String, text: text! as String, rect: _rect(rect)),
];

Iterable<List<Object?>> _entries(Object? json) {
  return (json as List<Object?>? ?? const []).cast<List<Object?>>();
}

Rect _rect(Object? json) {
  final [left, top, width, height] = (json! as List<Object?>)
      .map(_number)
      .toList();
  return Rect.fromLTWH(left, top, width, height);
}

double _number(Object? json) => (json! as num).toDouble();
