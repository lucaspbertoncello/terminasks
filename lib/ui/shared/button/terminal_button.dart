import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A button with a label inside a border.
class TerminalButton extends StatelessWidget {
  /// Creates a button that draws [label] and is read by it.
  const TerminalButton({
    required this.label,
    required this.onPressed,
    this.hasInitialFocus = false,
    super.key,
  });

  static const double _height = 30;
  static const double _radius = 4;

  // At each side, in characters.
  static const double _padding = 1.2;

  /// What the button says.
  final String label;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// Whether it takes the focus when it first appears.
  final bool hasInitialFocus;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final metrics = theme.metrics;
    final height = metrics.snap(_height);
    final border = metrics.hairline;
    final character = metrics.bodyCharacter;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      hasInitialFocus: hasInitialFocus,
      cornerRadius: _radius,
      builder: (_, states) {
        final isHovered = states.contains(WidgetState.hovered);
        return AnimatedContainer(
          duration: theme.motion.button,
          curve: theme.motion.soft,
          height: height,
          // The container adds the border to this.
          padding: EdgeInsets.only(
            left: metrics.snap(_padding * character),
            top:
                metrics.snap((height - TerminalTypography.bodyLine) / 2) -
                border,
            right: metrics.snap(_padding * character),
          ),
          decoration: BoxDecoration(
            color: isHovered ? colors.bg3 : null,
            border: Border.all(
              color: isHovered ? colors.fg3 : colors.line2,
              width: border,
            ),
            borderRadius: BorderRadius.circular(_radius),
          ),
          // It is what puts the right side of the button on a whole pixel.
          child: WholeWidth(
            child: Text(
              label,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: theme.typography.body.copyWith(color: colors.fg),
            ),
          ),
        );
      },
    );
  }
}
