import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The room between the agenda, [child], and what is around it.
class AgendaRoom extends StatelessWidget {
  /// Creates the room around [child].
  const AgendaRoom({required this.child, super.key});

  static const EdgeInsets _around = EdgeInsets.fromLTRB(16, 20, 16, 24);

  /// The agenda, which fills what is left.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final snap = TerminalTheme.of(context).metrics.snap;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        snap(_around.left),
        snap(_around.top),
        snap(_around.right),
        snap(_around.bottom),
      ),
      child: child,
    );
  }
}
