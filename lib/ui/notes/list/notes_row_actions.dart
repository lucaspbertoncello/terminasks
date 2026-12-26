import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The small buttons at the end of a row.
class NotesRowActions extends StatelessWidget {
  /// Creates the row of [children].
  const NotesRowActions({required this.children, super.key});

  static const double _gap = 4;
  static const double _end = 6;

  /// The buttons, in order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Padding(
      padding: EdgeInsets.only(right: metrics.snap(_end)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) SizedBox(width: metrics.snap(_gap)),
            NotesMiddle(
              room: NotesRowFrame.height,
              height: SmallButton.height,
              child: child,
            ),
          ],
        ],
      ),
    );
  }
}
