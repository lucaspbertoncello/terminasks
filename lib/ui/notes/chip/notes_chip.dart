import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// What a small button of the notes does, which is how it looks.
enum NotesChipKind {
  /// An action like any other.
  plain,

  /// An action that destroys: red under the mouse.
  delete,

  /// The answer that destroys for good, filled with red.
  confirm,

  /// The buttons at the head of the panel, taller and with no ground.
  head,
}

/// A small button of the panel of the notes.
class NotesChip extends StatelessWidget {
  /// Creates a button that says [label].
  const NotesChip({
    required this.label,
    required this.onPressed,
    this.kind = NotesChipKind.plain,
    this.semanticLabel,
    this.focusNode,
    this.opensList = false,
    this.isExpanded,
    super.key,
  });

  /// The height of a button of the kind [NotesChipKind.head].
  static const double headHeight = 28;

  /// The height of a button of the other kinds.
  static const double height = 24;

  static const double _side = 8;
  static const double _headSide = 10;

  /// What the button says.
  final String label;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// What the button does, which is how it looks.
  final NotesChipKind kind;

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
    final isHead = kind == NotesChipKind.head;
    final tall = isHead ? headHeight : height;
    final time = isHead ? motion.button : motion.option;
    // A browser has the letters of the small buttons one pixel below the middle.
    final lower = isHead ? 0 : metrics.hairline;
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
            metrics.insetIn(tall, size: TerminalTypography.smallLine) + lower,
            metrics.snap(isHead ? _headSide : _side),
            0,
          ),
          decoration: BoxDecoration(
            color: ground,
            border: Border.all(color: border, width: metrics.hairline),
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          // The line keeps its own height, at the top of the room.
          child: Align(
            alignment: Alignment.topLeft,
            widthFactor: 1,
            child: AnimatedDefaultTextStyle(
              duration: time,
              curve: motion.soft,
              style: theme.typography.small.copyWith(color: ink),
              child: opensList
                  ? _WordsAndArrow(label)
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
      (NotesChipKind.plain, false) || (NotesChipKind.delete, false) => (
        ground: colors.bg1,
        border: colors.line2,
        ink: colors.fg2,
      ),
      (NotesChipKind.plain, true) => (
        ground: colors.bg2,
        border: colors.fg3,
        ink: colors.fg,
      ),
      (NotesChipKind.delete, true) => (
        ground: colors.bg2,
        border: colors.red,
        ink: colors.red,
      ),
      (NotesChipKind.confirm, _) => (
        ground: colors.red,
        border: colors.red,
        ink: colors.onAccent,
      ),
      (NotesChipKind.head, false) => (
        ground: null,
        border: colors.line2,
        ink: colors.fg,
      ),
      (NotesChipKind.head, true) => (
        ground: colors.bg3,
        border: colors.fg3,
        ink: colors.fg,
      ),
    };
  }
}

/// The words of a button that opens a list, and the arrow after a space.
class _WordsAndArrow extends StatelessWidget {
  const _WordsAndArrow(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: WholeWidth(
            child: Text(
              words,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        SizedBox(width: metrics.snap(metrics.smallCharacter)),
        const TerminalGlyph(TerminalGlyphShape.expand),
      ],
    );
  }
}
