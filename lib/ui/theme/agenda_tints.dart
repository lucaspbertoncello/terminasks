import 'dart:ui';

import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

/// The colors of what the agenda draws in its hours and in its strips, made from
/// the palette and, in an item, from the color of its task.
final class AgendaTints {
  /// Makes them from the palette.
  const AgendaTints(this._colors);

  final TerminalColors _colors;

  /// The line across the title of a task that is done.
  Color get struckLine => fadeColor(_colors.fg3, 0.55);

  /// The ground of a block or of a chip of the color [ink].
  Color ground(Color ink, {required bool isHovered, required bool isDone}) {
    if (isDone) {
      return mixColors(ink, 0.08, _colors.bg);
    }
    return mixColors(ink, isHovered ? 0.26 : 0.17, _colors.bg);
  }

  /// The ground of a block that is being moved, over the others.
  Color movingGround(Color ink) => mixColors(ink, 0.3, _colors.bg2);

  /// The title of an item that is still to be done.
  Color title(Color ink) => mixColors(ink, 0.2, _colors.fg);

  /// The border of the box, when nothing turns it red.
  Color boxBorder(Color ink, {required bool isDone}) {
    return mixColors(ink, isDone ? 0.7 : 0.62, _colors.fg3);
  }

  /// The line of the grip at the foot of a block.
  Color grip(Color ink) => mixColors(ink, 0.6, _colors.fg3);

  /// The ground of the plate that tells [outcome].
  Color plateGround(AgendaOutcome outcome, {required bool isHovered}) {
    final (color, share) = switch (outcome) {
      AgendaOutcome.done => (_colors.green, isHovered ? 0.27 : 0.17),
      AgendaOutcome.late => (_colors.red, isHovered ? 0.28 : 0.18),
      AgendaOutcome.skipped => (_colors.fg3, isHovered ? 0.22 : 0.13),
    };
    return mixColors(color, share, _colors.bg);
  }

  /// The drawing on the plate that tells [outcome].
  Color plateInk(AgendaOutcome outcome) {
    return switch (outcome) {
      AgendaOutcome.done => mixColors(_colors.green, 0.85, _colors.fg),
      AgendaOutcome.late => mixColors(_colors.red, 0.88, _colors.fg),
      AgendaOutcome.skipped => _colors.fg3,
    };
  }
}
