import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/fields/chip_face.dart';
import 'package:terminasks/ui/board/form/fields/weekday_row.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// How the task comes back: one of four choices and, with `escolher dias`, the
/// seven days of the week under them.
class RepeatField extends StatelessWidget {
  /// Creates the field that shows [repetition].
  const RepeatField({
    required this.repetition,
    required this.onChoose,
    required this.onToggle,
    super.key,
  });

  static const double _gap = 6;

  // From the choices to the days.
  static const double _daysGap = 15;

  /// The choice and the marked days.
  final Repetition repetition;

  /// Hears the choice that was pressed.
  final ValueChanged<RepetitionKind> onChoose;

  /// Hears the day that was pressed, from 1, Monday, to 7.
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = metrics.snap(_gap);
    return FormLabel(
      'repetir:',
      labelKey: const ValueKey('label:5'),
      alignment: CrossAxisAlignment.start,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Repetir',
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final kind in RepetitionKind.values)
                  _Choice(
                    kind,
                    key: ValueKey('repeat:${_nameOf(kind)}'),
                    isChosen: kind == repetition.kind,
                    onPressed: () => onChoose(kind),
                  ),
              ],
            ),
          ),
          if (repetition.kind == RepetitionKind.chosen) ...[
            SizedBox(height: metrics.snap(_daysGap)),
            WeekdayRow(chosen: repetition.chosen, onToggle: onToggle),
          ],
        ],
      ),
    );
  }
}

/// The name that today's app gives to the button of [kind].
String _nameOf(RepetitionKind kind) => switch (kind) {
  RepetitionKind.none => 'none',
  RepetitionKind.everyDay => 'every',
  RepetitionKind.workdays => 'week',
  RepetitionKind.chosen => 'pick',
};

/// One of the four choices.
class _Choice extends StatelessWidget {
  const _Choice(
    this.kind, {
    required this.isChosen,
    required this.onPressed,
    super.key,
  });

  final RepetitionKind kind;
  final bool isChosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      semanticLabel: kind.label,
      isChosen: isChosen,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) => ChipFace(
        kind.label,
        isChosen: isChosen,
        isHovered: states.contains(WidgetState.hovered),
      ),
    );
  }
}
