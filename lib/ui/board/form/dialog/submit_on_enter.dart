import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Saves with Enter from what is inside, which keeps its focus.
///
/// Enter with Ctrl or the command key is left to who is around, and a held
/// Enter saves once.
class SubmitOnEnter extends StatelessWidget {
  /// Creates the listener around [child].
  const SubmitOnEnter({required this.onSubmit, required this.child, super.key});

  /// What Enter does.
  final VoidCallback onSubmit;

  /// What the Enter is heard from.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _hear,
      child: child,
    );
  }

  KeyEventResult _hear(FocusNode node, KeyEvent event) {
    final isEnter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    final keyboard = HardwareKeyboard.instance;
    if (!isEnter ||
        event is KeyUpEvent ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      onSubmit();
    }
    return KeyEventResult.handled;
  }
}
