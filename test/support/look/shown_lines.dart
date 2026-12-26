import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/text_areas/render_text_with_areas.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';

/// A line of the screen: what it says, and its box in the window.
typedef ShownLine = ({String text, Rect place});

/// Every paragraph with areas on the screen, from the first to the last: in a
/// note, one for each line of it.
List<RenderTextWithAreas> shownTexts(WidgetTester tester) {
  return tester.allRenderObjects.whereType<RenderTextWithAreas>().toList();
}

/// Where the units of [text] from [start] up to [end] are in the window: one
/// rectangle for each line of the screen, as high as the line.
List<Rect> unitsAt(RenderTextWithAreas text, int start, int end) {
  final corner = text.localToGlobal(Offset.zero);
  return [
    for (final piece in text.piecesOf(
      TextArea(
        start: start,
        end: end,
        takesLine: true,
        builder: (_, _) => const SizedBox.shrink(),
      ),
    ))
      piece.shift(corner),
  ];
}

/// The lines in which [text] is broken. An empty one is a line too, without
/// width.
List<ShownLine> shownLines(RenderTextWithAreas text) {
  final written = text.text.toPlainText();
  final lines = <ShownLine>[];
  var at = 0;
  for (final letter in written.characters) {
    final place = unitsAt(text, at, at + letter.length).firstOrNull;
    at += letter.length;
    final last = lines.lastOrNull;
    if (last == null || (place != null && place.top != last.place.top)) {
      lines.add((text: letter, place: place ?? Rect.zero));
    } else {
      // A space that goes beyond the room has no place.
      lines.last = (
        text: '${last.text}$letter',
        place: last.place.expandToInclude(place ?? last.place),
      );
    }
  }
  return lines.isEmpty
      ? [(text: '', place: text.localToGlobal(text.start) & Size.zero)]
      : lines;
}
