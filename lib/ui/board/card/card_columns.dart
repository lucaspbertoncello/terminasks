import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is at the right of the box of a card.
///
/// Without a note, the text goes over the button, which stands beside the
/// facts. With one, the two share a column of their own: the note at the foot
/// of the text, and the button below it, beside the facts.
class CardColumns extends StatelessWidget {
  /// Creates the columns of [text] and [facts].
  const CardColumns({
    required this.text,
    required this.facts,
    this.note,
    this.button,
    super.key,
  });

  static const double _gap = 10;
  static const double _factsTop = 8;

  /// The title and the description.
  final Widget text;

  /// What is below them.
  final Widget facts;

  /// The link to the note of the task; null when it has none.
  final Widget? note;

  /// The button that moves the task; null when it goes to no column.
  final Widget? button;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: note == null ? _plain(context) : _withNote(context, note),
    );
  }

  List<Widget> _plain(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return [
      text,
      SizedBox(height: metrics.snap(_factsTop)),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: facts),
          if (button case final button?) ...[
            SizedBox(width: metrics.snap(_gap)),
            button,
          ],
        ],
      ),
    ];
  }

  List<Widget> _withNote(BuildContext context, Widget note) {
    final metrics = TerminalTheme.of(context).metrics;
    final above = EdgeInsets.only(top: metrics.snap(_factsTop));
    final button = this.button;
    return [
      Table(
        columnWidths: {
          0: const FlexColumnWidth(),
          1: FixedColumnWidth(metrics.snap(_gap)),
          2: const IntrinsicColumnWidth(),
        },
        children: [
          TableRow(
            children: [
              text,
              const SizedBox.shrink(),
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.bottom,
                child: Align(alignment: Alignment.centerRight, child: note),
              ),
            ],
          ),
          if (button != null)
            TableRow(
              children: [
                Padding(padding: above, child: facts),
                const SizedBox.shrink(),
                Padding(
                  padding: above,
                  child: Align(alignment: Alignment.topRight, child: button),
                ),
              ],
            ),
        ],
      ),
      // Without a button, the facts have the whole width.
      if (button == null) Padding(padding: above, child: facts),
    ];
  }
}
