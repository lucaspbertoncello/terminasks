import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Puts [child], [height] high, in the middle of a place [room] high, on a
/// whole pixel: a line of the list or the head of the panel.
class NotesMiddle extends StatelessWidget {
  /// Creates the place of [child], in a row that aligns to the top.
  const NotesMiddle({
    required this.room,
    required this.height,
    required this.child,
    super.key,
  });

  /// How high the place is.
  final double room;

  /// How high [child] is.
  final double height;

  /// What is in the middle.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final left = metrics.snap(room) - metrics.snap(height);
    return Padding(
      padding: EdgeInsets.only(top: metrics.snap(left / 2)),
      child: child,
    );
  }
}
