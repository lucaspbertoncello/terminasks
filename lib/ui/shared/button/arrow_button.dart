import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A button with no border, with its glyph written or drawn on it, such as the
/// arrows that go back or forth in time. It takes the size that it is given.
class ArrowButton extends StatelessWidget {
  /// Creates the button written as [glyph].
  const ArrowButton(
    String this.glyph, {
    required this.semanticLabel,
    required this.onPressed,
    this.focusNode,
    this.textStyle,
    super.key,
  }) : shape = null;

  /// Creates the button with [shape] drawn on it.
  const ArrowButton.drawn(
    TerminalGlyphShape this.shape, {
    required this.semanticLabel,
    required this.onPressed,
    this.focusNode,
    super.key,
  }) : glyph = null,
       textStyle = null;

  /// What is written on it; null when it is drawn.
  final String? glyph;

  /// What is drawn on it; null when it is written.
  final TerminalGlyphShape? shape;

  /// The style of what is written on it; null takes the one of the body.
  final TextStyle? textStyle;

  /// What the screen reader says in place of the glyph.
  final String semanticLabel;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// The focus of the button, when somebody else needs to give it.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final motion = theme.motion;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) {
        final isHovered = states.contains(WidgetState.hovered);
        return AnimatedContainer(
          duration: motion.button,
          curve: motion.soft,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isHovered ? colors.bg3 : null,
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          child: AnimatedDefaultTextStyle(
            duration: motion.button,
            curve: motion.soft,
            style: (textStyle ?? theme.typography.body).copyWith(
              fontWeight: FontWeight.w600,
              color: isHovered ? colors.fg : colors.fg3,
            ),
            child: switch (shape) {
              final shape? => TerminalGlyph(shape),
              null => Text(glyph ?? '', softWrap: false),
            },
          ),
        );
      },
    );
  }
}
