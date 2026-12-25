import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A button with no border, written with its glyph, such as the arrows that go
/// back or forth in time. It takes the size that it is given.
class ArrowButton extends StatelessWidget {
  /// Creates the button written as [glyph].
  const ArrowButton(
    this.glyph, {
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  /// What is written on it.
  final String glyph;

  /// What the screen reader says in place of [glyph].
  final String semanticLabel;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final motion = theme.motion;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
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
            style: theme.typography.body.copyWith(
              fontWeight: FontWeight.w600,
              color: isHovered ? colors.fg : colors.fg3,
            ),
            child: Text(glyph, softWrap: false),
          ),
        );
      },
    );
  }
}
