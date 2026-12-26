import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A glyph drawn in the place of a letter, because the font does not have it or
/// draws it in another way.
///
/// The screen reader does not see it: whoever uses it says what it means.
class TerminalGlyph extends StatelessWidget {
  /// Creates the glyph of [shape].
  const TerminalGlyph(this.shape, {this.color, super.key});

  // What each one takes today, written in another font.
  static const Size _expand = Size(7.16, 20);
  static const Size _expandBody = Size(8.26, 24);
  static const Size _check = Size(9.73, 17.55);
  static const Size _forward = Size(7.16, 20);
  static const Size _icon = Size.square(iconSide);

  /// The side of the box of the glyphs that are icons in today's app, such as
  /// [TerminalGlyphShape.folder] and [TerminalGlyphShape.note].
  static const double iconSide = 16;

  /// The side of the box of [TerminalGlyphShape.loop], which is not as high as
  /// a line of text.
  static const double loopSide = 14;

  /// The side of the box of the drawings of a day that is over.
  static const double plateSide = 15;

  /// What is drawn.
  final TerminalGlyphShape shape;

  /// The color of the glyph; null takes the one of the text around it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final size = switch (shape) {
      TerminalGlyphShape.expand => _expand,
      TerminalGlyphShape.expandBody => _expandBody,
      TerminalGlyphShape.check => _check,
      TerminalGlyphShape.forward => _forward,
      TerminalGlyphShape.loop => const Size.square(loopSide),
      TerminalGlyphShape.doneMark ||
      TerminalGlyphShape.lateClock ||
      TerminalGlyphShape.skippedDash => const Size.square(plateSide),
      TerminalGlyphShape.close ||
      TerminalGlyphShape.folder ||
      TerminalGlyphShape.note ||
      TerminalGlyphShape.previous ||
      TerminalGlyphShape.next => _icon,
    };
    return CustomPaint(
      size: Size(metrics.snap(size.width), metrics.snap(size.height)),
      painter: GlyphPainter(
        shape: shape,
        color: color ?? DefaultTextStyle.of(context).style.color ?? colors.fg,
        metrics: metrics,
      ),
    );
  }
}
