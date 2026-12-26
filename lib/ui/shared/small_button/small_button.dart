import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/small_button/words_and_arrow.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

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
}

/// A small button of a panel: of the notes, or of the list of the routines.
class SmallButton extends StatelessWidget {
  /// Creates a button that says [label].
  const SmallButton({
    required this.label,
    required this.onPressed,
    this.kind = SmallButtonKind.plain,
    this.semanticLabel,
    this.focusNode,
    this.opensList = false,
    this.isExpanded,
    super.key,
  });

  /// The height of a button of the kind [SmallButtonKind.head].
  static const double headHeight = 28;

  /// The height of a button of the other kinds.
  static const double height = 24;

  static const double _side = 8;
  static const double _headSide = 10;

  /// What the button says.
  final String label;

  /// What a click, Enter or Space does; null disables the button, which looks as
  /// at rest and is out of Tab.
  final VoidCallback? onPressed;

  /// What the button does, which is how it looks.
  final SmallButtonKind kind;

  /// What the screen reader says in place of [label].
  final String? semanticLabel;

  /// The focus of the button, when who uses it needs to give it.
  final FocusNode? focusNode;

  /// Whether `▾` comes after [label], which is cut before it in a room that is
  /// too narrow.
  final bool opensList;

  /// Whether the list that it opens is open; null when it opens none.
  final bool? isExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final motion = theme.motion;
    final isHead = kind == SmallButtonKind.head;
    final tall = isHead ? headHeight : height;
    final time = isHead ? motion.button : motion.option;
    final typography = theme.typography;
    final style = isHead ? typography.small : typography.spacedSmall;
    // The line of a small button is as high as the whole button: a browser
    // starts it right below the border.
    final top = isHead
        ? metrics.insetIn(tall, size: TerminalTypography.smallLine)
        : 0.0;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      focusNode: focusNode,
      isExpanded: isExpanded,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) {
        final isHovered = states.contains(WidgetState.hovered);
        final (:ground, :border, :ink) = _colorsIn(theme, isHovered);
        return AnimatedContainer(
          duration: time,
          curve: motion.soft,
          height: metrics.snap(tall),
          // The container adds the border to this.
          padding: EdgeInsets.fromLTRB(
            metrics.snap(isHead ? _headSide : _side),
            top,
            metrics.snap(isHead ? _headSide : _side),
            0,
          ),
          decoration: BoxDecoration(
            color: ground,
            border: Border.all(color: border, width: metrics.hairline),
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          // The line starts at the top of the room, even when it is higher.
          child: Align(
            alignment: Alignment.topLeft,
            widthFactor: 1,
            child: AnimatedDefaultTextStyle(
              duration: time,
              curve: motion.soft,
              style: style.copyWith(color: ink),
              child: opensList
                  ? WordsAndArrow(label, style: style)
                  : WholeWidth(child: Text(label, softWrap: false)),
            ),
          ),
        );
      },
    );
  }

  ({Color? ground, Color border, Color ink}) _colorsIn(
    TerminalThemeData theme,
    bool isHovered,
  ) {
    final colors = theme.colors;
    return switch ((kind, isHovered)) {
      (SmallButtonKind.plain, false) || (SmallButtonKind.delete, false) => (
        ground: colors.bg1,
        border: colors.line2,
        ink: colors.fg2,
      ),
      (SmallButtonKind.plain, true) => (
        ground: colors.bg2,
        border: colors.fg3,
        ink: colors.fg,
      ),
      (SmallButtonKind.delete, true) => (
        ground: colors.bg2,
        border: colors.red,
        ink: colors.red,
      ),
      (SmallButtonKind.confirm, _) => (
        ground: colors.red,
        border: colors.red,
        ink: colors.onAccent,
      ),
      (SmallButtonKind.head, false) => (
        ground: null,
        border: colors.line2,
        ink: colors.fg,
      ),
      (SmallButtonKind.head, true) => (
        ground: colors.bg3,
        border: colors.fg3,
        ink: colors.fg,
      ),
    };
  }
}
