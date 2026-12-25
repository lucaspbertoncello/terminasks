import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';

/// The ring around what the keyboard reached, where it is drawn.
final Finder focusRing = find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint && widget.foregroundPainter is FocusRingPainter,
);
