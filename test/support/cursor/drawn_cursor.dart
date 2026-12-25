import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/cursor/cursor_painter.dart';

/// What a painting of the cursor draws: the outside of its border, in the
/// window, the radius of its corners, how much of it is seen, and the color of
/// the ring, with the opacity it is painted with.
typedef DrawnCursor = ({
  Rect border,
  Radius corner,
  double opacity,
  Color ring,
});

/// What the cursor draws now, or null when it draws nothing.
///
/// It is painted for this, and so may not be what is on the screen: that is in
/// the photo.
DrawnCursor? drawnCursor(WidgetTester tester) {
  final cursor = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is CursorPainter,
  );
  final canvas = TestRecordingCanvas();
  tester
      .widget<CustomPaint>(cursor)
      .painter!
      .paint(canvas, tester.getSize(cursor));
  final shapes = [
    for (final RecordedInvocation(:invocation) in canvas.invocations)
      if (invocation.memberName == #drawDRRect) invocation.positionalArguments,
  ];
  if (shapes.isEmpty) {
    return null;
  }
  final [[_, _, ring as Paint], [outside as RRect, _, border as Paint]] =
      shapes;
  return (
    border: outside.outerRect.shift(tester.getTopLeft(cursor)),
    corner: outside.tlRadius,
    opacity: border.color.a,
    ring: ring.color,
  );
}
