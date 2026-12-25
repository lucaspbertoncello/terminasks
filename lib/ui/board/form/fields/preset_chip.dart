import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// One ready-made stretch of hours, which says its hours when the mouse stops
/// on it.
class PresetChip extends StatelessWidget {
  /// Creates the chip of [preset].
  const PresetChip(
    this.preset, {
    required this.isChosen,
    required this.onPressed,
    super.key,
  });

  static const double _height = 28;
  static const double _side = 10;

  /// The stretch.
  final DayPreset preset;

  /// Whether the two hours of the form are the ones of this stretch.
  final bool isChosen;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TerminalTooltip(
      text: preset.hint,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: preset.label,
        isToggled: isChosen,
        cornerRadius: TerminalCorners.control,
        builder: (_, states) => _Face(
          preset.label,
          isChosen: isChosen,
          isHovered: states.contains(WidgetState.hovered),
        ),
      ),
    );
  }
}

/// What a chip draws.
class _Face extends StatelessWidget {
  const _Face(this.label, {required this.isChosen, required this.isHovered});

  final String label;
  final bool isChosen;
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
      height: metrics.snap(PresetChip._height),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(PresetChip._side)),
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
