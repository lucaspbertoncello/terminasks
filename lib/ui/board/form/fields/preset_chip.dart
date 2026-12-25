import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/ui/board/form/fields/chip_face.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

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
        builder: (_, states) => ChipFace(
          preset.label,
          isChosen: isChosen,
          isHovered: states.contains(WidgetState.hovered),
        ),
      ),
    );
  }
}
