import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';

/// Says why the control in [child] is locked: to the mouse that stops on it, in
/// a tooltip, and to the screen reader, with the control.
class LockedTooltip extends StatelessWidget {
  /// Creates the tooltip of the locked [child].
  const LockedTooltip({required this.why, required this.child, super.key});

  /// Why it is locked, in one line.
  final String why;

  /// The locked control, and nothing else that is heard.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TerminalTooltip(
      text: why,
      // The control is a node of its own: without this, the reason would be of
      // what is around it. The tooltip is what Windows hands to the screen
      // reader: there, the hint stops in the engine of Flutter.
      child: MergeSemantics(
        child: Semantics(hint: why, tooltip: why, child: child),
      ),
    );
  }
}
