import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Words of the line of the note, on the row of the letters of its buttons.
class NoteRowWords extends StatelessWidget {
  /// Creates the words of [text].
  const NoteRowWords(this.text, {super.key});

  static const double _top = 1;

  /// What they say.
  final String text;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return Padding(
      padding: EdgeInsets.only(top: metrics.snap(_top)),
      child: WholeWidth(
        child: SizedBox(
          height: metrics.snap(TerminalTypography.bodyLine),
          child: Text(
            text,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: typography.spacedSmall.copyWith(color: colors.fg3),
          ),
        ),
      ),
    );
  }
}
