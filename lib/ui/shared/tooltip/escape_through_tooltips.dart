import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Lets Escape do its work while a tooltip shows, which goes with the same
/// press, as in today's app.
///
/// On its own, Flutter keeps the first Escape for the tooltip.
class EscapeThroughTooltips extends StatefulWidget {
  /// Listens to the keyboard of the whole window while [child] is on the
  /// screen.
  const EscapeThroughTooltips({required this.child, super.key});

  /// The whole app.
  final Widget child;

  @override
  State<EscapeThroughTooltips> createState() => _EscapeThroughTooltipsState();
}

class _EscapeThroughTooltipsState extends State<EscapeThroughTooltips> {
  @override
  void initState() {
    super.initState();
    // Who comes first hears a key first, and Flutter only comes when a tooltip
    // opens.
    FocusManager.instance.addEarlyKeyEventHandler(_hearKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_hearKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  KeyEventResult _hearKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      // With no tooltip left, Flutter lets the key go on.
      RawTooltip.dismissAllToolTips();
    }
    return KeyEventResult.ignored;
  }
}
