import 'dart:ui';

/// The colors of the app in one tone, named by what they are for.
final class TerminalColors {
  /// Creates a set of colors.
  const TerminalColors({
    required this.bg,
    required this.bg1,
    required this.bg2,
    required this.bg3,
    required this.line,
    required this.line2,
    required this.fg,
    required this.fg2,
    required this.fg3,
    required this.blue,
    required this.cyan,
    required this.green,
    required this.yellow,
    required this.orange,
    required this.red,
    required this.violet,
    required this.pink,
    required this.accent,
    required this.onAccent,
    required this.brand,
    required this.lateLine,
    required this.shadow,
    required this.scrim,
    required this.hot,
    required this.onHot,
    required this.spark,
  });

  /// The ground of the window and of the panels.
  final Color bg;

  /// The ground of bars, dialogs and the calendar.
  final Color bg1;

  /// The ground of a card.
  final Color bg2;

  /// The ground under the mouse and of the active item.
  final Color bg3;

  /// The border of cards and bars.
  final Color line;

  /// The border of panels and fields, and a glyph that is off.
  final Color line2;

  /// The main text.
  final Color fg;

  /// The secondary text.
  final Color fg2;

  /// The faintest text: hints and empty places.
  final Color fg3;

  /// A color of category.
  final Color blue;

  /// A color of category.
  final Color cyan;

  /// Done, today and success.
  final Color green;

  /// Medium priority.
  final Color yellow;

  /// High priority.
  final Color orange;

  /// Late, error and removal.
  final Color red;

  /// The command line.
  final Color violet;

  /// A color of category.
  final Color pink;

  /// Focus and selection.
  final Color accent;

  /// The text over [accent].
  final Color onAccent;

  /// The color of the brand in today's app. The mark is drawn in [accent].
  final Color brand;

  /// The border of the panel of late tasks.
  final Color lateLine;

  /// The shadow of what floats.
  final Color shadow;

  /// The veil behind a dialog.
  final Color scrim;

  /// Extreme priority and its fuse.
  final Color hot;

  /// The text over [hot].
  final Color onHot;

  /// The spark at the tip of the fuse.
  final Color spark;
}
