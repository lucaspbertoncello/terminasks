import 'dart:ui';

import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/agenda_tints.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

/// The colors made from the ones of the palette, named by what they are for.
final class TerminalTints {
  /// Makes them from [colors], the palette in [tone].
  factory TerminalTints(TerminalColors colors, Tone tone) {
    final TerminalColors(:accent, :onAccent, :line2) = colors;
    return TerminalTints._(
      selection: fadeColor(accent, 0.32),
      struckLine: fadeColor(colors.fg3, 0.7),
      focusRing: fadeColor(accent, 0.18),
      cursorRing: fadeColor(accent, 0.16),
      primaryHover: switch (tone) {
        Tone.dark => mixColors(accent, 0.86, _white),
        Tone.light => mixColors(accent, 0.88, _black),
      },
      primaryKeyBorder: fadeColor(onAccent, 0.38),
      primaryKeyGround: fadeColor(onAccent, 0.1),
      doingCells: mixColors(colors.green, 0.42, line2),
      activeFilterBorder: mixColors(accent, 0.55, line2),
      activeFilterGround: fadeColor(accent, 0.09),
      lateDotOnAccent: switch (tone) {
        Tone.dark => const Color(0xFFB4322F),
        Tone.light => const Color(0xFFFFD9D4),
      },
      chosenPreset: fadeColor(accent, 0.14),
      agenda: AgendaTints(colors),
      chosenLength: fadeColor(onAccent, 0.7),
      createBorder: fadeColor(accent, 0.55),
      createGround: fadeColor(accent, 0.13),
      litCellLine: fadeColor(colors.fg, 0.26),
      struckNote: fadeColor(colors.fg3, 0.6),
      linkLine: fadeColor(accent, 0.55),
      linkGround: fadeColor(accent, 0.12),
      linkArrowGround: fadeColor(accent, 0.16),
      heatLevels: List.unmodifiable([
        colors.bg2,
        mixColors(accent, 0.24, colors.bg2),
        mixColors(accent, 0.46, colors.bg2),
        mixColors(accent, 0.72, colors.bg2),
        accent,
      ]),
    );
  }

  const TerminalTints._({
    required this.selection,
    required this.struckLine,
    required this.focusRing,
    required this.cursorRing,
    required this.primaryHover,
    required this.primaryKeyBorder,
    required this.primaryKeyGround,
    required this.doingCells,
    required this.activeFilterBorder,
    required this.activeFilterGround,
    required this.lateDotOnAccent,
    required this.chosenPreset,
    required this.agenda,
    required this.chosenLength,
    required this.createBorder,
    required this.createGround,
    required this.litCellLine,
    required this.struckNote,
    required this.linkLine,
    required this.linkGround,
    required this.linkArrowGround,
    required this.heatLevels,
  });

  static const Color _white = Color(0xFFFFFFFF);
  static const Color _black = Color(0xFF000000);

  /// The ground of the text that is selected.
  final Color selection;

  /// The line that crosses the title of a task that is done.
  final Color struckLine;

  /// The ring around a field that has the focus.
  final Color focusRing;

  /// The ring around the card under the cursor of the keyboard.
  final Color cursorRing;

  /// The ground of a primary button under the mouse.
  final Color primaryHover;

  /// The border of a key on a primary button.
  final Color primaryKeyBorder;

  /// The ground of a key on a primary button.
  final Color primaryKeyGround;

  /// The cells of what is under way, in the progress of the day.
  final Color doingCells;

  /// The border of a filter with something chosen.
  final Color activeFilterBorder;

  /// The ground of a filter with something chosen.
  final Color activeFilterGround;

  /// The dot of late tasks on the day that is open.
  final Color lateDotOnAccent;

  /// The ground of the ready-made stretch of hours that is chosen.
  final Color chosenPreset;

  /// The colors of the blocks and of the chips of the agenda.
  final AgendaTints agenda;

  /// How long the block is, beside the hour that is chosen in a list.
  final Color chosenLength;

  /// The border of the `+` of the line that creates something in a list.
  final Color createBorder;

  /// The ground of the same line, when it is the marked one.
  final Color createGround;

  /// The line inside a day of the heatmap that a click would choose.
  final Color litCellLine;

  /// The line that crosses what is done in a note.
  final Color struckNote;

  /// The line under a link of a note.
  final Color linkLine;

  /// The ground of a link of a note under the mouse.
  final Color linkGround;

  /// The ground of the arrow of a link under the mouse, in a note that is being
  /// written.
  final Color linkArrowGround;

  /// The five colors of a day of the heatmap, from an empty one to the
  /// strongest.
  final List<Color> heatLevels;
}
