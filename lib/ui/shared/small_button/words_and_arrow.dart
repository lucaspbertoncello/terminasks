import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The words of a button that opens a list, and the arrow after a space.
class WordsAndArrow extends StatelessWidget {
  /// Creates the words of [words] in [style].
  const WordsAndArrow(this.words, {required this.style, super.key});

  /// What the button says.
  final String words;

  /// The style of [words].
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :typography) = TerminalTheme.of(context);
    // The arrow is drawn on a line of the small text.
    final lower = typography.rowOf(style) - typography.rowOf(typography.small);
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
        Padding(
          padding: EdgeInsets.only(top: metrics.snap(lower)),
          child: const TerminalGlyph(TerminalGlyphShape.expand),
        ),
      ],
    );
  }
}
