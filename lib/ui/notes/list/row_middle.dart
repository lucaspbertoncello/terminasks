import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Puts [child], [height] high, in the middle of a line of a row, on a whole
/// pixel.
class RowMiddle extends StatelessWidget {
  /// Creates the place of [child], in a row that aligns to the top.
  const RowMiddle({required this.height, required this.child, super.key});

  /// How high [child] is.
  final double height;

  /// What is in the middle.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final left = metrics.snap(NotesRowFrame.height) - metrics.snap(height);
    return Padding(
      padding: EdgeInsets.only(top: metrics.snap(left / 2)),
      child: child,
    );
  }
}
