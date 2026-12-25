import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/window_glyph_painter.dart';

/// One of the buttons at the corner of the window.
///
/// Tab skips it: the keyboard has Alt+F4 and Win with the arrows, as in every
/// window.
class WindowButton extends StatelessWidget {
  /// Creates a button that draws [glyph] and is read as [label].
  const WindowButton({
    required this.glyph,
    required this.label,
    required this.onPressed,
    super.key,
  });

  static const Size _size = Size(46, 40);
  static const double _glyphSide = 10;

  /// The drawing of the button. The one that closes lights up in red.
  final WindowGlyph glyph;

  /// The name the screen reader says.
  final String label;

  /// What a click does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final metrics = theme.metrics;
    final motion = theme.motion;
    final width = metrics.snap(_size.width);
    final height = metrics.snap(_size.height);
    final glyphSide = metrics.snap(_glyphSide);
    final (hoverGround, hoverInk) = glyph == WindowGlyph.close
        ? (colors.red, colors.onAccent)
        : (colors.bg3, colors.fg);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      isFocusable: false,
      builder: (_, states) {
        final isHovered = states.contains(WidgetState.hovered);
        final ink = isHovered ? hoverInk : colors.fg2;
        return AnimatedContainer(
          duration: motion.button,
          curve: motion.soft,
          decoration: BoxDecoration(color: isHovered ? hoverGround : null),
          child: SizedBox(
            width: width,
            height: height,
            child: Padding(
              padding: EdgeInsets.only(
                left: metrics.snap((width - glyphSide) / 2),
                top: metrics.snap((height - glyphSide) / 2),
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: TweenAnimationBuilder(
                  tween: ColorTween(end: ink),
                  duration: motion.button,
                  curve: motion.soft,
                  builder: (_, color, _) => CustomPaint(
                    size: Size.square(glyphSide),
                    painter: WindowGlyphPainter(
                      glyph: glyph,
                      color: color ?? ink,
                      metrics: metrics,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
