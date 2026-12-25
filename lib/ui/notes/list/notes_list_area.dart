import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Where the list goes, below the head of the panel. It scrolls [child].
class NotesListArea extends StatelessWidget {
  /// Creates the area, which takes all the room it is given.
  const NotesListArea({required this.child, this.controller, super.key});

  static const double _above = 6;
  static const double _side = 10;
  static const double _below = 16;

  /// Who else scrolls the area, when somebody does. Two areas that take the
  /// place of each other cannot have the same one.
  final ScrollController? controller;

  /// What is in it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return KeyedSubtree(
      key: const ValueKey('list'),
      child: TerminalScrollArea(
        controller: controller,
        padding: EdgeInsets.fromLTRB(
          metrics.snap(_side),
          metrics.snap(_above),
          metrics.snap(_side),
          metrics.snap(_below),
        ),
        child: child,
      ),
    );
  }
}
