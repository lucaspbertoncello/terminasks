import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/window/window_glyph_painter.dart';

/// Every drawing of the window buttons on the screen.
final Finder windowGlyphs = find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is WindowGlyphPainter,
);
