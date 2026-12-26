import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What a small button does, which is how it looks.
enum SmallButtonKind {
  /// An action like any other.
  plain,

  /// An action that destroys: red under the mouse.
  delete,

  /// The answer that destroys for good, filled with red.
  confirm,

  /// The buttons at the head of the panel, taller and with no ground.
  head,

  /// A button on a line of the form, on the ground of its fields.
  field;

  /// The colors of a button of this kind in [theme], under the mouse when
  /// [isHovered]. Only a [field] is told apart by what [isChosen] in it.
  ({Color? ground, Color border, Color ink}) colorsIn(
    TerminalThemeData theme, {
    required bool isHovered,
    required bool isChosen,
  }) {
    final colors = theme.colors;
    return switch ((this, isHovered)) {
      (plain, false) || (delete, false) => (
        ground: colors.bg1,
        border: colors.line2,
        ink: colors.fg2,
      ),
      (plain, true) => (ground: colors.bg2, border: colors.fg3, ink: colors.fg),
      (delete, true) => (
        ground: colors.bg2,
        border: colors.red,
        ink: colors.red,
      ),
      (confirm, _) => (
        ground: colors.red,
        border: colors.red,
        ink: colors.onAccent,
      ),
      (head, false) => (ground: null, border: colors.line2, ink: colors.fg),
      (head, true) => (ground: colors.bg3, border: colors.fg3, ink: colors.fg),
      (field, _) => (
        ground: colors.bg,
        border: isChosen
            ? theme.tints.activeFilterBorder
            : (isHovered ? colors.fg3 : colors.line2),
        ink: isChosen || isHovered ? colors.fg : colors.fg2,
      ),
    };
  }
}
