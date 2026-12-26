import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// `nota ↗`, the link of a card to the note of its task.
class NoteLink extends StatelessWidget {
  /// Creates the link.
  const NoteLink({required this.isNarrow, required this.onPressed, super.key});

  static const double _height = 26;
  static const double _side = 12;
  static const double _narrowSide = 9;
  static const String _name = 'Abrir a nota desta tarefa';

  /// Whether its column is narrow, which leaves less on its sides.
  final bool isNarrow;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:tints, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    // Today's link has a border of one that is never seen.
    final side =
        metrics.snap(isNarrow ? _narrowSide : _side) + metrics.hairline;
    final top =
        metrics.insetIn(_height, size: TerminalTypography.smallLine) +
        metrics.hairline;
    return TerminalTooltip(
      text: _name,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: _name,
        cornerRadius: TerminalCorners.control,
        builder: (_, states) {
          final isHovered = states.contains(WidgetState.hovered);
          return AnimatedContainer(
            duration: motion.hover,
            curve: motion.soft,
            height: metrics.snap(_height),
            decoration: BoxDecoration(
              color: isHovered ? tints.linkGround : null,
              borderRadius: BorderRadius.circular(TerminalCorners.control),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, top, side, 0),
              child: _UnderlinedWords(isHovered: isHovered),
            ),
          );
        },
      ),
    );
  }
}

/// The word and the arrow, with a line that we paint: the one of the text is
/// not where a browser puts it.
class _UnderlinedWords extends StatelessWidget {
  const _UnderlinedWords({required this.isHovered});

  static const double _under = 3;

  // How wide today's app draws the arrow, which it takes from another font.
  static const double _arrow = 9.5;

  // The letters before it, the space too.
  static const int _letters = 5;

  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final style = typography.small.copyWith(color: colors.accent);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          // Never wider than today's: the column of the title has what is left.
          width: metrics.wholeWithin(
            _letters * metrics.smallCharacter + _arrow,
          ),
          child: Text('nota ↗', softWrap: false, style: style),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: typography.rowOf(style) + metrics.snap(_under),
          height: metrics.hairline,
          child: AnimatedContainer(
            duration: motion.hover,
            curve: motion.soft,
            color: isHovered ? colors.accent : tints.linkLine,
          ),
        ),
      ],
    );
  }
}
