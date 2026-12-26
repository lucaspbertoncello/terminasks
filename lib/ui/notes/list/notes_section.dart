import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The name of a part of the list, with a line beside it.
class NotesSection extends StatelessWidget {
  /// Creates the title [label].
  const NotesSection(this.label, {super.key});

  static const double _height = 30;
  static const double _side = 8;
  static const double _gap = 10;

  // Where the text of 24 and the line of 1 px stay, in the middle of it.
  static const double _textTop = 3;
  static const double _lineTop = 14.5;

  /// What the part holds.
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return SizedBox(
      height: metrics.snap(_height),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: metrics.snap(_textTop)),
              child: TallSmallText(
                child: WholeWidth(
                  child: Text(
                    label,
                    softWrap: false,
                    style: theme.typography.small.copyWith(
                      color: theme.colors.fg3,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: metrics.snap(_gap)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: metrics.snap(_lineTop)),
                child: SizedBox(
                  height: metrics.hairline,
                  child: ColoredBox(color: theme.colors.line),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
