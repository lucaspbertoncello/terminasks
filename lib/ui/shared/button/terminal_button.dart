import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/button_content.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What a button does, which is how it looks.
enum TerminalButtonKind {
  /// An action like any other: a border and no ground.
  plain,

  /// The main action of the screen, filled with the accent.
  primary,

  /// An action that destroys and stays out of the way: no border, grey, and
  /// red only under the mouse or the focus of the keyboard.
  quiet,

  /// The action that destroys for good, filled with red.
  danger,
}

/// A button with a label inside a border, and the key that does the same.
class TerminalButton extends StatelessWidget {
  /// Creates a button that draws [label].
  const TerminalButton({
    required this.label,
    required this.onPressed,
    this.kind = TerminalButtonKind.plain,
    this.isSmall = false,
    this.keyName,
    this.semanticLabel,
    this.hasInitialFocus = false,
    this.focusNode,
    this.disabledOpacity = .4,
    this.disabledCursor = SystemMouseCursors.basic,
    this.height = ButtonContent.defaultHeight,
    super.key,
  });

  // At each side, in characters.
  static const double _padding = 1.2;

  /// What the button says.
  final String label;

  /// What a click, Enter or Space does; null disables the button, which is then
  /// out of Tab. A tooltip around it still shows.
  final VoidCallback? onPressed;

  /// What the button does, which is how it looks.
  final TerminalButtonKind kind;

  /// Whether it writes in the small size, as where a question is asked.
  final bool isSmall;

  /// The key that does the same, drawn after the label; null when none does.
  final String? keyName;

  /// What the screen reader says in place of [label].
  final String? semanticLabel;

  /// Whether it takes the focus when it first appears.
  final bool hasInitialFocus;

  /// The focus of the button, when who uses it needs to give it.
  final FocusNode? focusNode;

  /// How much of it is seen while it is disabled, from 0 to 1.
  final double disabledOpacity;

  /// What the mouse shows over it while it is disabled.
  final MouseCursor disabledCursor;

  /// How high the button is, with its border.
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final character = isSmall ? metrics.smallCharacter : metrics.bodyCharacter;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      hasInitialFocus: hasInitialFocus,
      focusNode: focusNode,
      cornerRadius: TerminalCorners.control,
      disabledCursor: disabledCursor,
      builder: (_, states) {
        final (:ground, :border, :ink) = _colorsIn(theme, states);
        return Opacity(
          opacity: states.contains(WidgetState.disabled) ? disabledOpacity : 1,
          child: AnimatedContainer(
            duration: theme.motion.button,
            curve: theme.motion.soft,
            height: metrics.snap(height),
            // The container adds the border to this.
            padding: EdgeInsets.symmetric(
              horizontal: metrics.snap(_padding * character),
            ),
            decoration: BoxDecoration(
              color: ground,
              border: Border.all(color: border, width: metrics.hairline),
              borderRadius: BorderRadius.circular(TerminalCorners.control),
            ),
            child: TweenAnimationBuilder(
              tween: ColorTween(end: ink),
              duration: theme.motion.button,
              curve: theme.motion.soft,
              builder: (_, color, _) => ButtonContent(
                label: label,
                keyName: keyName,
                ink: color ?? ink,
                isSmall: isSmall,
                isOnAccent: kind == TerminalButtonKind.primary,
                height: height,
              ),
            ),
          ),
        );
      },
    );
  }

  ({Color? ground, Color border, Color ink}) _colorsIn(
    TerminalThemeData theme,
    Set<WidgetState> states,
  ) {
    final colors = theme.colors;
    final isHovered = states.contains(WidgetState.hovered);
    switch (kind) {
      case TerminalButtonKind.plain:
        return isHovered
            ? (ground: colors.bg3, border: colors.fg3, ink: colors.fg)
            : (ground: null, border: colors.line2, ink: colors.fg);
      case TerminalButtonKind.primary:
        final ground = isHovered ? theme.tints.primaryHover : colors.accent;
        // Its border does not show: it has the color of what is behind it.
        return (ground: ground, border: ground, ink: colors.onAccent);
      case TerminalButtonKind.quiet:
        final isLit = isHovered || states.contains(WidgetState.focused);
        return (
          ground: isLit ? colors.bg3 : null,
          border: colors.line2.withValues(alpha: 0),
          ink: isLit ? colors.red : colors.fg3,
        );
      case TerminalButtonKind.danger:
        return (ground: colors.red, border: colors.red, ink: colors.onAccent);
    }
  }
}
