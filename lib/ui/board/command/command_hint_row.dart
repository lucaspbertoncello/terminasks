import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A line of the suggestions: what may be typed and, beside it, what it does,
/// which goes on in other lines when it is long.
class CommandHintRow extends StatelessWidget {
  /// Creates the line of [hint], as wide as its room.
  const CommandHintRow(this.hint, {super.key});

  static const double _above = 2;

  // In characters.
  static const double _side = 1.4;
  static const double _nameWidth = 26;
  static const double _gap = 2;

  /// What is suggested.
  final CommandHint hint;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final style = typography.spacedSmall;
    // Each place from the start of the line, and only then on a whole pixel.
    double placeOf(double characters) {
      return metrics.snap(characters * metrics.smallCharacter);
    }

    final side = placeOf(_side);
    final nameEnd = placeOf(_side + _nameWidth);
    return MergeSemantics(
      child: ColoredBox(
        color: hint.isChosen ? colors.bg3 : colors.bg1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: side,
            vertical: metrics.snap(_above),
          ),
          // The name is as high as the note.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: nameEnd - side,
                  // A name breaks only at its space. A `Text` would also break
                  // it after each `|`.
                  child: Semantics(
                    label: hint.name,
                    child: TitleText(
                      hint.name,
                      key: const ValueKey('name'),
                      style: style.copyWith(
                        color: colors.fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: placeOf(_side + _nameWidth + _gap) - nameEnd),
                Expanded(
                  // What it does is not a title: each line is filled in turn.
                  child: Semantics(
                    label: hint.note,
                    child: TitleText(
                      hint.note,
                      key: const ValueKey('note'),
                      style: style.copyWith(color: colors.fg3),
                      evensEnd: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
