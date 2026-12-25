import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Shows the focus ring only when the focus came after a key, as the browser
/// does in today's app.
///
/// On its own, Flutter hides the ring after a finger, but not after a mouse.
class KeyboardFocusRing extends StatefulWidget {
  /// Watches the keyboard and the mouse of the whole window while [child] is on
  /// the screen.
  const KeyboardFocusRing({required this.child, super.key});

  /// The whole app.
  final Widget child;

  @override
  State<KeyboardFocusRing> createState() => _KeyboardFocusRingState();
}

class _KeyboardFocusRingState extends State<KeyboardFocusRing> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_hearKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_hearPointer);
  }

  @override
  void dispose() {
    // The strategy stays as it is: another one may have taken over already.
    FocusManager.instance.removeEarlyKeyEventHandler(_hearKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_hearPointer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  /// Runs before the key does anything: the focus it moves already has a ring.
  KeyEventResult _hearKey(KeyEvent event) {
    // A key that was down during a click comes up after it.
    if (event is KeyDownEvent) {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
    }
    return KeyEventResult.ignored;
  }

  void _hearPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
    }
  }
}
