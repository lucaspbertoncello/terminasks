import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What a small choice of the form draws: a label inside a border, lit when it
/// is the chosen one.
class ChipFace extends StatelessWidget {
  /// Creates the face of [label].
  const ChipFace(
    this.label, {
    required this.isChosen,
    required this.isHovered,
    super.key,
  });

  static const double _height = 28;
  static const double _side = 10;

  /// What it says.
  final String label;

  /// Whether it is lit.
  final bool isChosen;

  /// Whether the mouse is over it.
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    // The lit one looks the same under the mouse.
    final (ground, border, ink) = isChosen
        ? (tints.chosenPreset, colors.accent, colors.fg)
        : isHovered
        ? (colors.bg3, colors.fg3, colors.fg)
        : (null, colors.line2, colors.fg2);
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: metrics.snap(_height),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
      decoration: BoxDecoration(
        color: ground,
        border: Border.all(color: border, width: metrics.hairline),
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: AnimatedDefaultTextStyle(
        duration: motion.hover,
        curve: motion.soft,
        style: typography.small.copyWith(color: ink),
        child: Center(
          widthFactor: 1,
          child: WholeWidth(
            child: Text(
              label,
              softWrap: false,
              // Here, so that only the color goes little by little.
              style: isChosen
                  ? const TextStyle(fontWeight: FontWeight.w600)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
