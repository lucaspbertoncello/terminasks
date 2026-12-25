import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/ui/board/form/fields/preset_chip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The ready-made stretches of hours, which set the start and the end at once.
class PresetRow extends StatelessWidget {
  /// Creates the row, with [chosen] lit.
  const PresetRow({required this.chosen, required this.onChoose, super.key});

  static const double _gap = 6;

  /// The stretch that the two hours make, or null when they make none.
  final DayPreset? chosen;

  /// Hears the stretch that was pressed.
  final ValueChanged<DayPreset> onChoose;

  @override
  Widget build(BuildContext context) {
    final gap = TerminalTheme.of(context).metrics.snap(_gap);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Horários prontos',
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final preset in DayPreset.values)
            PresetChip(
              preset,
              key: ValueKey('preset:${preset.index}'),
              isChosen: preset == chosen,
              onPressed: () => onChoose(preset),
            ),
        ],
      ),
    );
  }
}
