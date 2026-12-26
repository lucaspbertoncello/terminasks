import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_lines.dart';
import 'package:terminasks/ui/shared/title/title_measures.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What a column without any task says. It takes all the width it is given.
///
/// Its lines are broken as those of a title: in today's app, neither one leaves
/// a short word alone on the last line.
class EmptyColumnNote extends StatelessWidget {
  /// Creates the note that says [text].
  const EmptyColumnNote(this.text, {super.key});

  static const String _mark = '~';

  // Above and below the text.
  static const double _padding = 2;

  // At its sides, in characters. It is not moved to a whole pixel: it paints
  // no box, and what it leaves decides where the lines break.
  static const double _side = 0.4;

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final style = typography.body.copyWith(color: colors.fg3);
    final said = '$_mark $text';
    final measures = measureTitle(
      said,
      style: style,
      scaler: MediaQuery.textScalerOf(context),
    );
    return Semantics(
      container: true,
      label: text,
      excludeSemantics: true,
      child: SizedBox(
        key: const ValueKey('empty'),
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _side * metrics.bodyCharacter,
            vertical: metrics.snap(_padding),
          ),
          child: LayoutBuilder(
            builder: (_, room) {
              final lines = titleLines(
                said,
                edges: measures.edges,
                width: room.maxWidth,
                ellipsis: measures.ellipsis,
                letterSize: measures.size,
                pixelRatio: metrics.pixelRatio,
                splitsWords: true,
              ).lines.join('\n');
              return Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: _mark,
                      style: TextStyle(color: colors.line2),
                    ),
                    TextSpan(text: lines.substring(_mark.length)),
                  ],
                ),
                softWrap: false,
                style: style,
                // An arrow may come from another font, which would make its
                // line higher.
                strutStyle: StrutStyle.fromTextStyle(
                  style,
                  forceStrutHeight: true,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
